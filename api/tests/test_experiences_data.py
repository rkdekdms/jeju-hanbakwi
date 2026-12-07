"""경험하기 처음 자료(api/data/experiences.json)와 영어 글(experiences_en.json)이 지킬 규칙.

웹 lib/experiences.test.ts 에 있던 자료 검사를 자료와 함께 서버로 옮긴 것입니다. 실제 정보만 싣고 사진 출처를 꼭 밝히기 위해서입니다.
"""

import re

from services.experiences import english_table, seed_places

PLACES = seed_places()
EN = english_table()


def digits(text: str) -> str:
    return re.sub(r"[^0-9]", "", text)


def amounts(text: str) -> list[str]:
    # 요금은 금액 밖의 숫자가 섞일 수 있어, 쉼표 있는 금액만 뽑아 견줍니다.
    return re.findall(r"\d{1,3}(?:,\d{3})+", text)


def test_every_place_has_source_kinds_and_priced_programs():
    for p in PLACES:
        assert re.match(r"^https?://", p["source"]), p["name"]
        assert p["kinds"] and p["programs"], p["name"]
        for g in p["programs"]:
            assert g["price"] and g["duration"], g["title"]


def test_slugs_and_names_are_unique_and_slugs_are_lowercase():
    assert len({p["name"] for p in PLACES}) == len(PLACES)
    slugs = [p["slug"] for p in PLACES]
    assert len(set(slugs)) == len(slugs)
    assert all(re.fullmatch(r"[a-z-]+", s) for s in slugs)


def test_without_main_phone_every_program_has_phone():
    for p in PLACES:
        if not p["contact"]:
            assert all(g["contact"] for g in p["programs"]), p["name"]


def test_links_are_https_and_checked_is_a_date():
    for p in PLACES:
        assert not p["homepage"] or p["homepage"].startswith("https://"), p["name"]
        assert not p["instagram"] or p["instagram"].startswith("https://www.instagram.com/"), p["name"]
        assert re.fullmatch(r"\d{4}-\d{2}-\d{2}", p["checked"]), p["name"]


def test_amenities_when_present_are_complete():
    for p in PLACES:
        a = p["amenities"]
        if a:
            assert a["facilities"], p["name"]
            assert all(a[k] for k in ("kids", "sameDay", "accessible", "language")), p["name"]


def test_photos_credit_their_source():
    for p in PLACES:
        photo = p["photo"]
        if photo["kind"] == "place":
            assert photo["license"].startswith("CC"), p["name"]
            assert photo["page"].startswith("https://commons.wikimedia.org/"), p["name"]
        if photo["kind"] == "official":
            assert photo["src"].startswith("/images/official/"), p["name"]
            assert photo["credit"] and photo["page"].startswith("https://"), p["name"]
        if photo["kind"] == "product":
            assert re.fullmatch(r"/images/products/jeju-\d{3}\.png", photo["src"]), p["name"]
            assert photo["page"].startswith("https://thesool.com/"), p["name"]


def test_english_has_every_place_with_same_facts():
    assert set(EN) == {p["slug"] for p in PLACES}
    for ko in PLACES:
        en = EN[ko["slug"]]
        assert digits(en["address"]) == digits(ko["address"]), ko["name"]
        assert len(en["kinds"]) == len(ko["kinds"]), ko["name"]
        assert bool(en["amenities"]) == bool(ko["amenities"]), ko["name"]
        if ko["amenities"]:
            assert len(en["amenities"]["facilities"]) == len(ko["amenities"]["facilities"]), ko["name"]
        assert len(en["programs"]) == len(ko["programs"]), ko["name"]
        for kp, ep in zip(ko["programs"], en["programs"]):
            assert amounts(ep["price"]) == amounts(kp["price"]), kp["title"]
            assert digits(ep["duration"]) == digits(kp["duration"]), kp["title"]
            # 전화는 옮기지 않으므로 영어 파일에 없어야 합니다(언제나 DB 값을 씀).
            assert "contact" not in ep


def test_english_keeps_cc_photo_credit():
    # CC 사진은 저작자 · 라이선스를 그대로 적어야 합니다(표기 조건).
    for ko in PLACES:
        if ko["photo"]["kind"] == "place":
            en = EN[ko["slug"]]["photo"]
            assert (en["credit"], en["license"]) == (ko["photo"]["credit"], ko["photo"]["license"])
