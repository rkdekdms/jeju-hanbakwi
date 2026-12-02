"""술 글을 영어로 바꿔 주는 곳. 영어 글은 api/data/sools_en.json 에 미리 옮겨 둔 것만 씁니다(AI 를 그때그때 부르지 않음).

왜 파일로: 40가지뿐이고 바뀔 일이 드물어서, DB 칸을 늘리는 것보다 사람이 읽고 고치기 쉬운 파일 하나가 낫습니다.
파일을 만드는 도구는 tools/translate_sools.py 입니다.
"""

import json
from functools import lru_cache
from pathlib import Path

EN_FILE = Path(__file__).resolve().parent.parent / "data" / "sools_en.json"

# 영어로 바꾸는 칸. kind(주종) · address · id 는 그대로 둡니다(갈래 거르기가 주종 한국어 앞글자를 봄).
TRANSLATED_FIELDS = ("name", "brewery", "intro", "feature", "awards")


@lru_cache
def english_table() -> dict[str, dict]:
    """{술 id: {name, brewery, intro, feature, awards}}. 파일이 없으면 빈 표(그러면 한국어 그대로 나감)."""
    if not EN_FILE.exists():
        return {}
    return json.loads(EN_FILE.read_text(encoding="utf-8"))


def localize(sool: dict, lang: str, table: dict[str, dict] | None = None) -> dict:
    """lang 이 "en" 이면 영어가 있는 칸만 바꾼 새 dict 를 돌려줍니다. 원본 dict 는 건드리지 않습니다."""
    if lang != "en":
        return sool
    english = (table if table is not None else english_table()).get(sool.get("id"), {})
    # 빈 영어 칸은 한국어를 그대로 둡니다(아무것도 안 보이는 것보다 낫기 때문).
    return {**sool, **{k: english[k] for k in TRANSLATED_FIELDS if english.get(k)}}


def localize_list(sools: list[dict], lang: str) -> list[dict]:
    return [localize(s, lang) for s in sools]


def localize_picks(result: dict, lang: str) -> dict:
    """추천 결과(items 안에 sool 이 든 모양)의 술만 바꿉니다. 고르는 방법 · 이유 글은 그대로입니다."""
    if lang != "en":
        return result
    return {**result, "items": [{**item, "sool": localize(item["sool"], lang)} for item in result["items"]]}
