"""취향 추천(GET /sools/taste · services/sool_taste.py). docs/api.md 의 점수 약속을 지키는지 확인합니다."""

from services.sool_taste import Scent, Strength, Taste, recommend_by_taste, score_sool


def sool(sool_id, kind="약주", abv=None, text=""):
    return {"id": sool_id, "kind": kind, "abv": abv, "intro": text, "feature": ""}


def test_strength_inside_three_neighbor_one_unknown_zero():
    def s(abv):
        return score_sool(sool("x", abv=abv), Strength.medium, Taste.sweet, Scent.any)[0]

    assert s(16) == 3     # 13~25 안
    assert s(40) == 1     # 바로 옆(진하게)
    assert s(None) == 0   # 도수 모름
    assert s(0.2) == 0    # 1도 미만은 원본 오류로 보고 0점


def test_taste_word_two_and_matching_kind_one():
    score, reasons = score_sool(sool("x", kind="과실주", text="상큼한 감귤 향"), Strength.light, Taste.sour, Scent.any)
    assert score == 3 and reasons == ["소개 글에 '상큼'"]


def test_scent_word_two_and_any_zero():
    s = sool("x", text="제주 감귤로 빚었다")
    assert score_sool(s, Strength.strong, Taste.bitter, Scent.citrus)[0] == 2
    assert score_sool(s, Strength.strong, Taste.bitter, Scent.any)[0] == 0


def test_sorted_by_score_zero_dropped_max_five():
    sools = [sool("zero", kind="탁주", text="")] + [sool(f"s{i}", kind="리큐르", abv=16, text="달콤") for i in range(7)]
    result = recommend_by_taste(sools, Strength.medium, Taste.sweet, Scent.any)
    assert result["total"] == 5
    assert [i["sool"]["id"] for i in result["items"]] == ["s0", "s1", "s2", "s3", "s4"]  # 같은 점수는 목록 순서


def test_route_returns_items_with_reasons(client):
    body = client.get("/sools/taste", params={"strength": "strong", "taste": "clean", "scent": "grain"}).json()
    assert body["items"][0]["sool"]["id"] == "gosori"  # 40도 · 증류주
    assert all("reasons" in i for i in body["items"])


def test_route_rejects_unknown_or_missing_values(client):
    assert client.get("/sools/taste", params={"strength": "x", "taste": "clean", "scent": "any"}).status_code == 422
    assert client.get("/sools/taste", params={"strength": "light"}).status_code == 422


def test_taste_route_is_not_read_as_sool_id(client):
    assert client.get("/sools/taste", params={"strength": "light", "taste": "sweet", "scent": "any"}).status_code == 200
