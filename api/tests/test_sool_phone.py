"""술 응답에 붙는 문의 전화(services/sool_phone.py)."""

from services.sool_phone import phone_table, with_phone


def test_with_phone_adds_number_from_table_and_keeps_original():
    sool = {"id": "jeju-002", "name": "귀감"}
    result = with_phone(sool, {"jeju-002": "064-767-9800"})
    assert result["phone"] == "064-767-9800"
    assert "phone" not in sool


def test_unknown_id_gets_empty_phone():
    assert with_phone({"id": "nope"}, {})["phone"] == ""


def test_phone_file_has_all_40_items():
    """api/data/sool_phones.json 이 공공데이터 40가지(jeju-001 ~ jeju-040) 번호를 모두 갖고 있는지."""
    assert sorted(phone_table()) == [f"jeju-{n:03d}" for n in range(1, 41)]
