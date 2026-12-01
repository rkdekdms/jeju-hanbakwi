"""음식 궁합 추천(GET /sools/pairing · services/sool_pairing.py). docs/api.md 의 약속을 지키는지 확인합니다."""

from services.sool_pairing import families_of, recommend


def test_direct_mention_scores_two(client):
    body = client.get("/sools/pairing", params={"food": "삼겹살"}).json()
    assert body["items"][0]["sool"]["id"] == "gyul-wine"
    assert body["items"][0]["score"] == 2
    assert "삼겹살" in body["items"][0]["reason"]


def test_same_family_scores_one_and_comes_after(client):
    # 삼겹살 → 돼지고기 갈래 → "흑돼지주물럭"이 적힌 오메기술도 1점으로 뒤에 옵니다.
    body = client.get("/sools/pairing", params={"food": "삼겹살"}).json()
    assert [(i["sool"]["id"], i["score"]) for i in body["items"]] == [("gyul-wine", 2), ("omegi", 1)]
    assert body["families"] == ["돼지고기"]
    assert body["total"] == 2


def test_spaces_are_ignored_and_one_letter_food_matches_word_end(client):
    # "광어 회"의 회 → 해산물. 오메기술의 "갈치조림", 고소리술의 "방어회"가 맞고, 같은 1점이라 목록 순서대로 옵니다.
    body = client.get("/sools/pairing", params={"food": "광어 회"}).json()
    assert [(i["sool"]["id"], i["score"]) for i in body["items"]] == [("omegi", 1), ("gosori", 1)]
    assert body["families"] == ["해산물"]


def test_no_match_is_empty_list(client):
    body = client.get("/sools/pairing", params={"food": "아이스크림"}).json()
    assert body["items"] == [] and body["total"] == 0


def test_blank_or_too_long_food_is_rejected(client):
    assert client.get("/sools/pairing", params={"food": "   "}).status_code == 422
    assert client.get("/sools/pairing").status_code == 422
    assert client.get("/sools/pairing", params={"food": "가" * 31}).status_code == 422


def test_pairing_route_is_not_read_as_sool_id(client):
    assert client.get("/sools/pairing", params={"food": "회"}).status_code == 200


def test_one_letter_food_does_not_match_inside_word():
    # "전"(부침)이 "전복"에 걸리면 안 됩니다.
    sools = [{"id": "a", "feature": "전복, 소라"}, {"id": "b", "feature": "파전, 막걸리"}]
    assert [i["sool"]["id"] for i in recommend("김치전", sools)["items"]] == ["b"]


def test_one_letter_food_is_not_found_in_ordinary_words():
    # "좋게"(게) · "완전"(전)은 음식이 아닙니다. "방어회"의 회만 낱말 끝에서 찾습니다.
    sools = [{"id": "a", "feature": "샐러드와 즐기면 기분 좋게, 완전 상쾌"}, {"id": "b", "feature": "방어회"}]
    assert [i["sool"]["id"] for i in recommend("꽃게", sools[:1])["items"]] == []
    assert [i["sool"]["id"] for i in recommend("김치전", sools[:1])["items"]] == []
    assert [i["sool"]["id"] for i in recommend("광어회", sools)["items"]] == ["b"]


def test_reason_does_not_repeat_family_name():
    sools = [{"id": "a", "feature": "해산물"}, {"id": "b", "feature": "방어회"}]
    assert [i["reason"] for i in recommend("꽃게", sools)["items"]] == ["해산물", "해산물: 방어회"]


def test_families_of():
    assert families_of("양념치킨") == ["닭 · 오리", "매콤한 음식"]
    assert families_of("아이스크림") == []
