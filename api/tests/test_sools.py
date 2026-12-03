"""제주의 술 주소(내 과제). docs/api.md 의 /sools 약속을 지키는지 확인합니다."""


def test_sools_all(client):
    body = client.get("/sools").json()
    assert body["total"] == 5 and len(body["items"]) == 5
    assert set(body["items"][0]) == {
        "id", "name", "kind", "abv", "volume_ml", "intro", "feature", "brewery", "address", "homepage", "phone", "awards",
        "lat", "lng", "location_precision", "image_url", "image_source_url",
    }
    assert body["source"]["url"].startswith("https://www.data.go.kr/")


def test_sools_group_takju_includes_high_and_low(client):
    body = client.get("/sools", params={"group": "탁주"}).json()
    assert [s["id"] for s in body["items"]] == ["takju-high", "takju-low"]
    assert body["total"] == 2


def test_sools_group_without_match_is_empty(client):
    body = client.get("/sools", params={"group": "리큐르"}).json()
    assert body["items"] == [] and body["total"] == 0


def test_sools_unknown_group_is_rejected(client):
    assert client.get("/sools", params={"group": "맥주"}).status_code == 422


def test_sool_missing_values_stay_null(client):
    gyul = client.get("/sools/gyul-wine").json()
    assert gyul["abv"] is None and gyul["volume_ml"] is None


def test_sool_detail_and_404(client):
    assert client.get("/sools/omegi").json()["name"] == "오메기술"
    missing = client.get("/sools/없는-술")
    assert missing.status_code == 404
    assert "detail" in missing.json()
