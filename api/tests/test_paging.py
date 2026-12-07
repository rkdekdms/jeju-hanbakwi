"""커서 기반 페이지 나누기(services/paging.py)와 관리자 찾기 주소의 cursor · limit. docs/api.md "관리자"."""

import pytest

from config import settings
from services.paging import BadCursor, decode_cursor, encode_cursor, paginate

PASSWORD = "test-admin-password-1234"
AUTH = {"X-Admin-Password": PASSWORD}


@pytest.fixture(autouse=True)
def admin_on(monkeypatch):
    monkeypatch.setattr(settings, "admin_password", PASSWORD)


def rows(n):
    return [{"id": f"r{i:02d}", "sort_order": i} for i in range(1, n + 1)]


def test_cursor_round_trip_and_bad_cursor():
    assert decode_cursor(encode_cursor((3, "jeju-003"))) == (3, "jeju-003")
    for bad in ("!!!", encode_cursor((1,)), "eyJ4IjoxfQ"):  # 망가짐 · 모양 틀림 · dict
        with pytest.raises(BadCursor):
            decode_cursor(bad)


def test_paginate_walks_every_row_once():
    data = rows(7)
    seen, cursor = [], None
    while True:
        page = paginate(data, "id", cursor, 3)
        assert page["total"] == 7
        seen += [r["id"] for r in page["items"]]
        cursor = page["next_cursor"]
        if cursor is None:
            break
    assert seen == [r["id"] for r in data]


def test_cursor_keeps_place_when_rows_change_before_it():
    data = rows(6)
    first = paginate(data, "id", None, 3)
    # 앞쪽 줄 하나가 숨겨져(빠져) 줄 수가 바뀌어도, 다음 쪽은 본 줄 바로 뒤부터(쪽 번호였다면 r04 를 건너뜀)
    changed = [r for r in data if r["id"] != "r01"]
    second = paginate(changed, "id", first["next_cursor"], 3)
    assert [r["id"] for r in second["items"]] == ["r04", "r05", "r06"]
    assert second["next_cursor"] is None


def test_same_sort_order_is_split_by_id():
    data = [{"id": i, "sort_order": 0} for i in ("b", "a", "c")]
    first = paginate(data, "id", None, 2)
    assert [r["id"] for r in first["items"]] == ["a", "b"]
    assert [r["id"] for r in paginate(data, "id", first["next_cursor"], 2)["items"]] == ["c"]


def test_admin_sools_pages_with_cursor(client):
    first = client.get("/admin/sools", headers=AUTH, params={"limit": 2}).json()
    assert [s["id"] for s in first["items"]] == ["takju-high", "takju-low"]
    assert first["total"] == 5 and first["next_cursor"]
    second = client.get("/admin/sools", headers=AUTH, params={"limit": 2, "cursor": first["next_cursor"]}).json()
    assert [s["id"] for s in second["items"]] == ["omegi", "gosori"]
    last = client.get("/admin/sools", headers=AUTH, params={"limit": 2, "cursor": second["next_cursor"]}).json()
    assert [s["id"] for s in last["items"]] == ["gyul-wine"]
    assert last["next_cursor"] is None


def test_admin_search_and_cursor_work_together(client):
    # 찾기 결과(탁주 2건) 안에서 나눕니다.
    first = client.get("/admin/sools", headers=AUTH, params={"q": "탁주", "limit": 1}).json()
    assert first["total"] == 2
    second = client.get("/admin/sools", headers=AUTH, params={"q": "탁주", "limit": 1, "cursor": first["next_cursor"]}).json()
    assert [s["id"] for s in first["items"] + second["items"]] == ["takju-high", "takju-low"]
    assert second["next_cursor"] is None


def test_admin_experiences_pages_with_cursor(client):
    first = client.get("/admin/experiences", headers=AUTH, params={"limit": 3}).json()
    assert [p["slug"] for p in first["items"]] == ["seongeup", "gosori", "gottbatt"]
    second = client.get("/admin/experiences", headers=AUTH, params={"limit": 3, "cursor": first["next_cursor"]}).json()
    assert [p["slug"] for p in second["items"]] == ["saemju"]
    assert second["next_cursor"] is None


def test_bad_cursor_and_limit(client):
    assert client.get("/admin/sools", headers=AUTH, params={"cursor": "!!!"}).status_code == 400
    assert client.get("/admin/experiences", headers=AUTH, params={"cursor": "!!!"}).status_code == 400
    assert client.get("/admin/sools", headers=AUTH, params={"limit": 0}).status_code == 422
    assert client.get("/admin/sools", headers=AUTH, params={"limit": 101}).status_code == 422
