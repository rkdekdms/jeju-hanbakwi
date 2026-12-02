"""술 글 영어로 바꾸기(docs/api.md "술 주소의 언어")를 확인합니다."""

import json

import pytest

import services.sool_i18n as i18n
from tools.make_sool_seed import read_rows

ENGLISH = {
    "omegi": {
        "name": "Omegi-sul",
        "brewery": "Omegi Brewery",
        "intro": "A millet wine from Jeju.",
        "feature": "",  # 비어 있으면 한국어를 그대로 둬야 함
        "awards": ["2020 Award"],
    }
}


@pytest.fixture
def english(monkeypatch):
    """진짜 파일 대신 위의 작은 표를 쓰게 합니다."""
    monkeypatch.setattr(i18n, "english_table", lambda: ENGLISH)


def test_korean_is_returned_as_is():
    sool = {"id": "omegi", "name": "오메기술"}
    assert i18n.localize(sool, "ko", ENGLISH) is sool


def test_english_replaces_only_filled_fields():
    sool = {"id": "omegi", "name": "오메기술", "kind": "약주", "feature": "갈치조림과 잘 어울린다.", "awards": []}
    en = i18n.localize(sool, "en", ENGLISH)
    assert en["name"] == "Omegi-sul" and en["awards"] == ["2020 Award"]
    assert en["feature"] == "갈치조림과 잘 어울린다."  # 영어가 빈 칸은 한국어 그대로
    assert en["kind"] == "약주"  # 주종은 바꾸지 않음(갈래 거르기용)
    assert sool["name"] == "오메기술"  # 원본은 그대로


def test_sool_without_english_stays_korean():
    sool = {"id": "unknown", "name": "모르는 술"}
    assert i18n.localize(sool, "en", ENGLISH)["name"] == "모르는 술"


def test_list_and_detail_in_english(client, english):
    names = {s["id"]: s["name"] for s in client.get("/sools", params={"lang": "en"}).json()["items"]}
    assert names["omegi"] == "Omegi-sul"
    assert client.get("/sools/omegi", params={"lang": "en"}).json()["intro"] == "A millet wine from Jeju."
    assert client.get("/sools/omegi").json()["name"] == "오메기술"  # lang 이 없으면 한국어


def test_recommendations_keep_picking_in_korean_but_show_english(client, english):
    body = client.get("/sools/pairing", params={"food": "갈치조림", "lang": "en"}).json()
    omegi = next(item for item in body["items"] if item["sool"]["id"] == "omegi")
    assert omegi["sool"]["name"] == "Omegi-sul"
    assert omegi["reason"].startswith("직접 언급")  # 고르는 방법 · 이유는 그대로


def test_unknown_lang_is_rejected(client):
    assert client.get("/sools", params={"lang": "ja"}).status_code == 422


def test_english_file_covers_every_sool():
    """api/data/sools_en.json 이 공공데이터 40가지를 빠짐없이, 같은 모양으로 갖고 있는지."""
    table = json.loads(i18n.EN_FILE.read_text(encoding="utf-8"))
    rows = read_rows()
    assert set(table) == {r["id"] for r in rows}
    for row in rows:
        english = table[row["id"]]
        assert set(english) == set(i18n.TRANSLATED_FIELDS), row["id"]
        assert english["name"].strip() and english["brewery"].strip(), row["id"]
        assert bool(english["intro"].strip()) == bool(row["intro"].strip()), row["id"]
        assert len(english["awards"]) == len(row["awards"]), row["id"]  # 수상을 지어내거나 빠뜨리지 않음
