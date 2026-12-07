"""경험하기 체험(/experiences · /admin/experiences, services/experiences.py). docs/api.md "경험하기"."""

import pytest

from config import settings
from services import experiences

PASSWORD = "test-admin-password-1234"
AUTH = {"X-Admin-Password": PASSWORD}

NEW_PLACE = {
    "slug": "hallim-brewery",
    "name": " 한림 양조 체험장 ",
    "area": "제주시 한림읍",
    "kinds": ["막걸리 빚기", " "],
    "contact": "064-000-0000",
    "homepage": "https://example.com",
    "checked": "2026-12-07",
    "programs": [{"title": "막걸리 빚기", "duration": "1시간", "price": "30,000원"}],
}


@pytest.fixture(autouse=True)
def admin_on(monkeypatch):
    monkeypatch.setattr(settings, "admin_password", PASSWORD)


def test_public_list_has_the_four_places_and_checked_date(client):
    body = client.get("/experiences").json()
    assert [p["slug"] for p in body["items"]] == ["seongeup", "gosori", "gottbatt", "saemju"]
    assert body["total"] == 4
    assert body["checked"] == "2026-12-03"
    assert sum(len(p["programs"]) for p in body["items"]) == 8


def test_english_changes_words_but_keeps_facts(client):
    ko = client.get("/experiences/gottbatt").json()
    en = client.get("/experiences/gottbatt?lang=en").json()
    assert en["name"] == "Jeju Gottbatt"
    assert en["programs"][0]["price"] == "KRW 99,000"
    # 전화 · 링크 · 사진 파일은 옮기지 않고 DB 값 그대로
    assert (en["contact"], en["homepage"], en["photo"]["src"]) == (ko["contact"], ko["homepage"], ko["photo"]["src"])


def test_english_keeps_korean_programs_when_count_changed():
    place = {"slug": "gosori", "name": "고소리", "programs": [{"title": "가"}, {"title": "나"}]}
    out = experiences.localize(place, "en")
    assert out["name"] != "고소리"
    assert [p["title"] for p in out["programs"]] == ["가", "나"]


def test_hidden_place_is_gone_from_public_but_restorable(client):
    assert client.delete("/admin/experiences/gosori", headers=AUTH).json()["hidden"] is True
    assert "gosori" not in [p["slug"] for p in client.get("/experiences").json()["items"]]
    assert client.get("/experiences/gosori").status_code == 404
    assert client.post("/admin/experiences/gosori/restore", headers=AUTH).json()["hidden"] is False
    assert client.get("/experiences/gosori").status_code == 200


def test_without_table_public_uses_seed_and_writes_say_run_007(client, repo):
    repo.experiences_ready = False
    assert client.get("/experiences").json()["total"] == 4
    assert client.get("/admin/experiences", headers=AUTH).json()["total"] == 4
    res = client.put("/admin/experiences/gosori", headers=AUTH, json={**NEW_PLACE, "slug": None})
    assert res.status_code == 503
    assert "007_experiences.sql" in res.json()["detail"]


def test_admin_needs_password(client):
    assert client.get("/admin/experiences").status_code == 401
    assert client.delete("/admin/experiences/gosori", headers={"X-Admin-Password": "x"}).status_code == 401


def test_admin_search_by_name_kind_and_program_and_status(client, repo):
    repo.list_experiences()[0]["hidden"] = True

    def slugs(**params):
        return [p["slug"] for p in client.get("/admin/experiences", headers=AUTH, params=params).json()["items"]]

    assert slugs(q="곶 밭") == ["gottbatt"]            # 띄어쓰기 무시
    assert slugs(q="진(GIN)") == ["gottbatt"]          # 프로그램 이름
    assert slugs(q="누룩") == ["seongeup", "gosori"]    # 꼬리표
    assert slugs(status="hidden") == ["seongeup"]
    assert "seongeup" not in slugs(status="visible")


def test_create_cleans_input_and_rejects_same_slug(client):
    res = client.post("/admin/experiences", headers=AUTH, json=NEW_PLACE)
    assert res.status_code == 201
    body = res.json()
    assert (body["name"], body["kinds"], body["photo"], body["hidden"]) == ("한림 양조 체험장", ["막걸리 빚기"], None, False)
    assert client.get("/experiences/hallim-brewery").json()["programs"][0]["price"] == "30,000원"
    assert client.post("/admin/experiences", headers=AUTH, json=NEW_PLACE).status_code == 409


def test_update_keeps_photo_and_amenities(client):
    before = client.get("/experiences/saemju").json()
    body = {**NEW_PLACE, "name": "제주샘주 체험관"}
    body.pop("slug")
    res = client.put("/admin/experiences/saemju", headers=AUTH, json=body)
    assert res.status_code == 200
    after = client.get("/experiences/saemju").json()
    assert after["name"] == "제주샘주 체험관"
    assert (after["photo"], after["amenities"]) == (before["photo"], before["amenities"])
    assert client.put("/admin/experiences/nope", headers=AUTH, json=body).status_code == 404


@pytest.mark.parametrize(
    "change",
    [
        {"slug": "Bad Slug"},
        {"programs": []},
        {"programs": [{"title": " "}]},
        {"homepage": "www.x"},
        {"contact": "전화"},
        {"checked": "2026/12/07"},
    ],
)
def test_bad_input_is_422(client, change):
    assert client.post("/admin/experiences", headers=AUTH, json={**NEW_PLACE, **change}).status_code == 422
