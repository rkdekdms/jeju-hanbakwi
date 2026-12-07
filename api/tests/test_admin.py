"""관리자 모드(/admin/sools…, services/sool_admin.py · admin_auth.py). docs/api.md "관리자"."""

import pytest

from config import settings
from services import sool_admin
from tests.fakes import SOOLS

PASSWORD = "test-admin-password-1234"
AUTH = {"X-Admin-Password": PASSWORD}

NEW_SOOL = {
    "name": "  한라 생막걸리 ",
    "kind": "탁주(저도)",
    "abv": 6,
    "volume_ml": 750,
    "intro": "새로 나온 막걸리",
    "brewery": "테스트 양조장",
    "phone": "064-000-0000",
    "awards": ["2026 대회 은상", "  "],
}


@pytest.fixture(autouse=True)
def admin_on(monkeypatch):
    monkeypatch.setattr(settings, "admin_password", PASSWORD)


def test_password_is_required(client):
    assert client.get("/admin/check").status_code == 401
    assert client.get("/admin/check", headers={"X-Admin-Password": "wrong"}).status_code == 401
    assert client.get("/admin/check", headers=AUTH).json() == {"ok": True}


def test_admin_is_off_without_server_password(client, monkeypatch):
    monkeypatch.setattr(settings, "admin_password", "")
    assert client.get("/admin/check", headers={"X-Admin-Password": ""}).status_code == 503


def test_too_many_wrong_passwords_is_429(client):
    for _ in range(5):
        client.get("/admin/check", headers={"X-Admin-Password": "wrong"})
    # 맞는 비밀번호여도 1분 동안은 막힙니다(맞혀 보기를 늦추려고).
    assert client.get("/admin/check", headers=AUTH).status_code == 429


def test_search_by_name_brewery_kind_and_status(client, repo):
    repo.sools[0]["hidden"] = True

    def ids(**params):
        return [s["id"] for s in client.get("/admin/sools", params=params, headers=AUTH).json()["items"]]

    assert len(ids()) == len(SOOLS)  # 숨긴 술도 보임
    assert ids(q="오메기") == ["omegi"]
    assert ids(q="고 소리") == ["gosori"]  # 띄어쓰기 무시
    assert ids(q="증류주") == ["gosori"]
    assert ids(status="hidden") == ["takju-high"]
    assert "takju-high" not in ids(status="visible")
    assert ids(group="탁주") == ["takju-high", "takju-low"]


def test_create_gives_next_id_and_cleans_fields(client, repo):
    repo.sools.append({**SOOLS[0], "id": "jeju-041"})
    res = client.post("/admin/sools", json=NEW_SOOL, headers=AUTH)
    assert res.status_code == 201
    body = res.json()
    assert body["id"] == "jeju-042"
    assert body["name"] == "한라 생막걸리"
    assert body["awards"] == ["2026 대회 은상"]
    assert body["phone"] == "064-000-0000" and body["hidden"] is False
    # 공개 목록에도 바로 나옵니다.
    assert "jeju-042" in [s["id"] for s in client.get("/sools").json()["items"]]


def test_update_and_missing_id(client):
    res = client.put("/admin/sools/omegi", json={**NEW_SOOL, "name": "오메기술 (고침)"}, headers=AUTH)
    assert res.status_code == 200 and res.json()["name"] == "오메기술 (고침)"
    assert client.get("/sools/omegi").json()["name"] == "오메기술 (고침)"
    assert client.put("/admin/sools/none", json=NEW_SOOL, headers=AUTH).status_code == 404


def test_hide_then_restore(client):
    assert client.delete("/admin/sools/gosori", headers=AUTH).json()["hidden"] is True
    assert client.get("/sools/gosori").status_code == 404
    assert "gosori" not in [s["id"] for s in client.get("/sools").json()["items"]]
    assert client.post("/admin/sools/gosori/restore", headers=AUTH).json()["hidden"] is False
    assert client.get("/sools/gosori").status_code == 200


def test_bad_input_is_422(client):
    for bad in ({**NEW_SOOL, "name": "  "}, {**NEW_SOOL, "abv": 120}, {**NEW_SOOL, "homepage": "javascript:x"},
                {**NEW_SOOL, "phone": "전화번호"}, {**NEW_SOOL, "awards": ["가" * 101]}):
        assert client.post("/admin/sools", json=bad, headers=AUTH).status_code == 422


def test_db_without_006_columns_says_what_to_do(client, repo, monkeypatch):
    def broken(sool_id, fields):
        raise RuntimeError("Could not find the 'hidden' column of 'sools'")

    monkeypatch.setattr(repo, "update_sool", broken)
    res = client.delete("/admin/sools/gosori", headers=AUTH)
    assert res.status_code == 503 and "006_sool_admin.sql" in res.json()["detail"]


def test_new_id_and_phone_from_db_first():
    assert sool_admin.new_id([{"id": "jeju-009"}, {"id": "omegi"}, {"id": "jeju-040"}]) == "jeju-041"
    assert sool_admin.new_id([]) == "jeju-001"
    assert sool_admin.admin_view({"id": "x", "phone": "064-1"})["phone"] == "064-1"
