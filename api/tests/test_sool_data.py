"""제주의 술 원본 데이터(supabase/data/jeju-sool-public.csv)와 DB 에 넣는 SQL 이 맞는지 확인합니다.

왜: 화면은 서버(DB)에서 술을 받으므로, 데이터가 틀리면 화면 테스트로는 잡히지 않습니다.
"""

import re
from pathlib import Path

from constants import SOOL_GROUPS
from tools.make_sool_seed import PHONES, TARGET, build, build_phones, read_rows

ITEMS = read_rows()


def test_between_20_and_100_items_with_unique_ids():
    ids = [item["id"] for item in ITEMS]
    assert 20 <= len(ids) <= 100
    assert len(set(ids)) == len(ids)


def test_every_item_belongs_to_a_group_and_every_group_is_used():
    groups = [next((g for g in SOOL_GROUPS if item["kind"].startswith(g)), None) for item in ITEMS]
    assert None not in groups
    assert set(groups) == set(SOOL_GROUPS)


def test_every_brewery_is_in_jeju():
    for item in ITEMS:
        assert "제주" in item["address"] or "서귀포" in item["address"], item["id"]


def test_awards_are_split_by_year():
    gosori = next(i for i in ITEMS if i["name"] == "고소리술" and i["kind"] == "증류주")
    assert len(gosori["awards"]) == 7
    assert gosori["awards"][0].startswith("2011")


def test_seed_sql_is_up_to_date():
    """CSV 를 고치고 seed 를 다시 만들지 않았으면 실패합니다. → api/tools/make_sool_seed.py 실행"""
    assert Path(TARGET).read_text(encoding="utf-8") == build(ITEMS)


def test_phone_file_is_up_to_date():
    """CSV 의 문의전화를 고치고 api/data/sool_phones.json 을 다시 만들지 않았으면 실패합니다."""
    assert Path(PHONES).read_text(encoding="utf-8") == build_phones(ITEMS)


def test_every_item_has_jeju_coordinates_and_precision():
    for item in ITEMS:
        assert item["lat"] and item["lng"], item["id"]
        assert 33.0 < float(item["lat"]) < 33.7 and 126.0 < float(item["lng"]) < 127.0, item["id"]
        assert item["location_precision"] in ("건물", "도로", "동네"), item["id"]


def test_every_item_has_a_phone_number():
    """전화 걸기 버튼이 바로 쓸 수 있게 "064-767-9800" 모양만 받습니다(지역번호 · 휴대폰 · 070)."""
    for item in ITEMS:
        assert re.fullmatch(r"0\d{1,2}-\d{3,4}-\d{4}", item["phone"]), item["id"]


def test_photo_paths_and_sources():
    for item in ITEMS:
        if item["image_url"]:
            assert item["image_url"].startswith("/images/products/jeju-"), item["id"]
            # 배경을 지운 투명 사진(cut_product_backgrounds.py)만 쓰므로 모두 PNG 입니다.
            assert item["image_url"].endswith(".png"), item["id"]
            assert item["image_source_url"].startswith("https://thesool.com/"), item["id"]
