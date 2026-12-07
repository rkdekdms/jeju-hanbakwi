"""관리자 AI 명령(/admin/ai/plan · apply, services/admin_ai.py). Gemini 는 가짜 답으로 바꿔 부릅니다."""

import pytest

from config import settings
from services import admin_ai, gemini

PASSWORD = "test-admin-password-1234"
AUTH = {"X-Admin-Password": PASSWORD}


@pytest.fixture(autouse=True)
def admin_on(monkeypatch):
    monkeypatch.setattr(settings, "admin_password", PASSWORD)
    monkeypatch.setattr(settings, "gemini_api_key", "fake-key")


def fake_ai(monkeypatch, answer):
    monkeypatch.setattr(gemini, "ask_json", lambda *a, **k: {"reply": "", **answer})


def plan(client, message="x"):
    return client.post("/admin/ai/plan", json={"message": message}, headers=AUTH).json()


def apply(client, actions):
    return client.post("/admin/ai/apply", json={"actions": actions}, headers=AUTH).json()["results"]


def test_needs_password_and_key(client, monkeypatch):
    assert client.post("/admin/ai/plan", json={"message": "x"}).status_code == 401
    monkeypatch.setattr(settings, "gemini_api_key", "")
    assert client.post("/admin/ai/plan", json={"message": "x"}, headers=AUTH).status_code == 503


def test_schema_limits_target_to_real_ids(repo):
    schema = admin_ai._schema_for(repo)
    enum = schema["properties"]["sool_updates"]["items"]["properties"]["target"]["enum"]
    assert "omegi" in enum and "jeju-999" not in enum
    assert "target" not in schema["properties"]["sool_creates"]["items"]["properties"]


def test_plan_does_not_change_db_and_apply_creates(client, repo, monkeypatch):
    before = len(repo.sools)
    fake_ai(monkeypatch, {"sool_creates": [{"label": "새 술", "sool": {"name": "한라 막걸리", "kind": "탁주(저도)", "brewery": "한라양조", "abv": 6.0, "volume_ml": 750.0}}]})
    p = plan(client)
    assert len(repo.sools) == before and p["actions"][0]["error"] == ""
    assert apply(client, p["actions"])[0]["ok"] and len(repo.sools) == before + 1
    assert repo.sools[-1]["volume_ml"] == 750


def test_update_changes_only_given_fields(client, repo, monkeypatch):
    changes = [{"field": "intro", "value": "다듬은 소개"}, {"field": "abv", "value": "14.5"}, {"field": "awards", "value": "금상" + chr(10) + "은상"}]
    fake_ai(monkeypatch, {"sool_updates": [{"target": "omegi", "label": "소개 정리", "changes": changes}]})
    p = plan(client)
    assert p["actions"][0]["fields"] == {"intro": "다듬은 소개", "abv": 14.5, "awards": ["금상", "은상"]}
    assert apply(client, p["actions"])[0]["ok"]
    omegi = repo.get_sool_any("omegi")
    assert omegi["intro"] == "다듬은 소개" and omegi["abv"] == 14.5 and omegi["name"] == "오메기술"


def test_bad_change_values_are_dropped_or_blocked(client, repo, monkeypatch):
    fake_ai(monkeypatch, {"sool_updates": [
        {"target": "omegi", "label": "x", "changes": [{"field": "id", "value": "hack"}, {"field": "abv", "value": "많이"}]},
        {"target": "omegi", "label": "y", "changes": [{"field": "abv", "value": "500"}]},
    ]})
    first, second = plan(client)["actions"]
    assert first["error"] == "바꿀 내용이 없어요."  # 허용 안 된 칸 · 숫자 아닌 값은 버려짐
    assert "abv" in second["error"]  # 범위 밖 도수는 막힘


def test_invented_id_and_bad_values_are_blocked(client, repo, monkeypatch):
    fake_ai(monkeypatch, {
        "sool_updates": [{"target": "jeju-999", "label": "없는 술", "changes": [{"field": "intro", "value": "x"}]}],
        "sool_creates": [{"label": "도수 이상", "sool": {"name": "a", "kind": "약주", "brewery": "b", "abv": 500.0}}],
    })
    p = plan(client)
    assert len(p["actions"]) == 2 and all(a["error"] for a in p["actions"])
    assert not any(r["ok"] for r in apply(client, p["actions"]))


def test_apply_rechecks_what_screen_sent(client, repo):
    bad = {"op": "sool_update", "target": "nope", "label": "가짜", "fields": {"intro": "x"}, "error": ""}
    assert apply(client, [bad])[0]["ok"] is False


def test_hide_and_restore(client, repo):
    acts = [{"op": "sool_hide", "target": "gosori", "label": "숨기기"}]
    apply(client, acts)
    assert repo.get_sool_any("gosori")["hidden"] is True
    apply(client, [{**acts[0], "op": "sool_restore"}])
    assert repo.get_sool_any("gosori")["hidden"] is False


def test_place_create_and_ai_failure(client, repo, monkeypatch):
    fake_ai(monkeypatch, {"place_creates": [{"label": "체험 추가", "place": {"slug": "new-place", "name": "새 체험", "programs": [{"title": "빚기"}]}}]})
    p = plan(client)
    assert p["actions"][0]["error"] == "" and p["actions"][0]["target"] == "new-place"
    assert apply(client, p["actions"])[0]["ok"]
    assert repo.get_experience("new-place")["name"] == "새 체험"

    def boom(*a, **k):
        raise gemini.AiError("x")

    monkeypatch.setattr(gemini, "ask_json", boom)
    assert client.post("/admin/ai/plan", json={"message": "x"}, headers=AUTH).status_code == 503
