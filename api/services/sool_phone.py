"""술 응답에 양조장 문의 전화(phone)를 붙이는 곳. 번호는 api/data/sool_phones.json 에서 읽습니다.

왜 DB 칸이 아니라 파일로: 40가지뿐이고 바뀔 일이 드물어(영어 글 sools_en.json 과 같은 까닭),
배포 DB 를 손으로 바꾸지 않고 서버 배포만으로 반영되게 했습니다.
파일은 tools/make_sool_seed.py 가 supabase/data/jeju-sool-public.csv 의 문의전화 칸으로 만듭니다.
"""

import json
from functools import lru_cache
from pathlib import Path

PHONE_FILE = Path(__file__).resolve().parent.parent / "data" / "sool_phones.json"


@lru_cache
def phone_table() -> dict[str, str]:
    """{술 id: "064-767-9800"}. 파일이 없으면 빈 표(그러면 phone 은 "")."""
    if not PHONE_FILE.exists():
        return {}
    return json.loads(PHONE_FILE.read_text(encoding="utf-8"))


def with_phone(sool: dict, table: dict[str, str] | None = None) -> dict:
    """phone 을 붙인 새 dict 를 돌려줍니다. 원본 dict 는 건드리지 않습니다.
    관리자가 DB 에 적은 번호(006 의 phone 칸)가 있으면 그것을 먼저 씁니다."""
    if sool.get("phone"):
        return {**sool}
    phones = table if table is not None else phone_table()
    return {**sool, "phone": phones.get(sool.get("id"), "")}


def with_phones(sools: list[dict]) -> list[dict]:
    return [with_phone(s) for s in sools]
