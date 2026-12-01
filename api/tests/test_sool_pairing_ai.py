"""음식으로 찾기의 AI 추천(services/sool_pairing_ai.py). 진짜 AI 대신 가짜 답을 넣어 확인합니다."""

import pytest

from services import gemini
from services.sool_pairing_ai import build_prompt, recommend_with_ai
from tests.fakes import SOOLS


def fake_ask(answer):
    calls = []

    def ask(prompt, schema):
        calls.append(prompt)
        return answer

    ask.calls = calls
    return ask


def on():
    return True


def test_ai_picks_come_first_then_rule_without_duplicates():
    ask = fake_ask({"picks": [{"id": "gosori", "reason": "깔끔한 끝맛이 기름기를 정리해요"},
                              {"id": "gyul-wine", "reason": "감귤 향이 산뜻해요"}]})
    result = recommend_with_ai("삼겹살", SOOLS, ask=ask, enabled=on)
    assert result["mode"] == "ai"
    assert [(i["sool"]["id"], i["score"], i["by"]) for i in result["items"]] == [
        ("gosori", 3, "ai"), ("gyul-wine", 3, "ai"), ("omegi", 1, "rule"),
    ]
    assert result["total"] == 3


def test_made_up_or_repeated_ids_are_dropped():
    ask = fake_ask({"picks": [{"id": "없는-술", "reason": "지어낸 술"},
                              {"id": "omegi", "reason": "좋아요"}, {"id": "omegi", "reason": "또"},
                              {"id": "gosori", "reason": ""}]})
    result = recommend_with_ai("갈치조림", SOOLS, ask=ask, enabled=on)
    ai_ids = [i["sool"]["id"] for i in result["items"] if i["by"] == "ai"]
    assert ai_ids == ["omegi"]


def test_ai_failure_falls_back_to_rule():
    def broken(prompt, schema):
        raise gemini.AiError("Timeout")

    result = recommend_with_ai("삼겹살", SOOLS, ask=broken, enabled=on)
    assert result["mode"] == "rule"
    assert [i["by"] for i in result["items"]] == ["rule", "rule"]


def test_without_key_ai_is_not_called():
    ask = fake_ask({"picks": [{"id": "gosori", "reason": "x"}]})
    result = recommend_with_ai("삼겹살", SOOLS, ask=ask, enabled=lambda: False)
    assert ask.calls == [] and result["mode"] == "rule"


def test_at_most_three_items_ai_first():
    sools = [{"id": f"s{i}", "name": f"술{i}", "kind": "약주", "abv": 13, "feature": "방어회, 전복", "intro": ""} for i in range(6)]
    ask = fake_ask({"picks": [{"id": "s5", "reason": "AI 가 고름"}]})
    result = recommend_with_ai("광어회", sools, ask=ask, enabled=on)
    assert [i["sool"]["id"] for i in result["items"]] == ["s5", "s0", "s1"]
    assert result["total"] == 3

    rule_only = recommend_with_ai("광어회", sools, ask=ask, enabled=lambda: False)
    assert rule_only["total"] == 3


def test_long_reason_is_cut():
    ask = fake_ask({"picks": [{"id": "gosori", "reason": "가" * 200}]})
    item = recommend_with_ai("회", SOOLS, ask=ask, enabled=on)["items"][0]
    assert len(item["reason"]) == 60


def test_prompt_lists_only_db_sools_and_quotes_food():
    prompt = build_prompt("마라탕", SOOLS)
    assert '"마라탕"' in prompt
    for s in SOOLS:
        assert s["id"] in prompt


def test_ask_json_without_key_raises():
    with pytest.raises(gemini.AiError):
        gemini.ask_json("x", {})


def test_route_returns_mode_and_by(client):
    # 테스트에서는 키를 비우므로(conftest) 규칙 결과가 나와야 합니다.
    body = client.get("/sools/pairing", params={"food": "삼겹살"}).json()
    assert body["mode"] == "rule"
    assert all(i["by"] == "rule" for i in body["items"])
