"""supabase/data/jeju-sool-public.csv → supabase/seed_sools.sql 과 api/data/sool_phones.json 을 만듭니다.

왜: 공공데이터에서 정제한 제주 술 40건을 손으로 SQL 에 옮겨 적으면 따옴표 하나에도 틀리기 쉽습니다.
CSV 를 고친 뒤 이 파일을 다시 실행하면 SQL 이 새로 만들어집니다.
전화번호는 DB 칸 대신 서버 파일(sool_phones.json)에 둡니다 — services/sool_phone.py 의 설명 참고.

실행 (저장소 폴더에서):  api\\.venv\\Scripts\\python.exe api/tools/make_sool_seed.py
"""

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "supabase" / "data" / "jeju-sool-public.csv"
TARGET = ROOT / "supabase" / "seed_sools.sql"
PHONES = ROOT / "api" / "data" / "sool_phones.json"
PRODUCT_URL = "https://thesool.com/front/find/M000000082/view.do?productId={pid}"


def read_rows() -> list[dict]:
    """CSV 를 읽어 DB 칸 이름으로 바꿉니다. id 는 CSV 의 번호로 만듭니다(예: jeju-001)."""
    with SOURCE.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    return [
        {
            "id": f"jeju-{int(r['번호']):03d}",
            "name": r["제품명"],
            "kind": r["주종"],
            "abv": r["알콜도수"] or None,
            "volume_ml": r["용량ml"] or None,
            "intro": r["제품소개"],
            "feature": r["특징"],
            "brewery": r["양조장"],
            "address": r["양조장주소"],
            "homepage": r["홈페이지"],
            "phone": r["문의전화"],
            # 수상내역은 "2011 …, 2012 …" 처럼 쉼표로 이어져 있어, 쉼표 뒤가 연도로 시작할 때만 나눕니다.
            "awards": [a.strip() for a in _split_awards(r["수상내역"]) if a.strip()],
            "sort_order": int(r["번호"]),
            "lat": r["위도"] or None,
            "lng": r["경도"] or None,
            "location_precision": r["좌표정확도"],
            # 사진 파일은 각자 PC 에만 있습니다(git 제외). 경로만 DB 에 두고, 파일이 없으면 화면이 갈래 사진으로 대신합니다.
            "image_url": f"/images/products/{r['사진파일']}" if r["사진파일"] else None,
            "image_source_url": PRODUCT_URL.format(pid=r["더술상품ID"]) if r["더술상품ID"] else None,
        }
        for r in rows
    ]


def _split_awards(text: str) -> list[str]:
    parts, current = [], ""
    for piece in text.split(","):
        if current and piece.strip()[:4].isdigit():
            parts.append(current)
            current = piece
        else:
            current = f"{current},{piece}" if current else piece
    if current:
        parts.append(current)
    return parts


def sql_text(value: str) -> str:
    """작은따옴표를 두 번 써서 SQL 글자로 만듭니다."""
    return "'" + value.replace("'", "''") + "'"


def sql_number(value) -> str:
    return "null" if value is None else str(value)


def sql_text_or_null(value) -> str:
    return "null" if value is None else sql_text(value)


def sql_array(values: list[str]) -> str:
    if not values:
        return "'{}'::text[]"
    return "array[" + ",".join(sql_text(v) for v in values) + "]::text[]"


def row_sql(item: dict) -> str:
    cells = [
        sql_text(item["id"]),
        sql_text(item["name"]),
        sql_text(item["kind"]),
        sql_number(item["abv"]),
        sql_number(item["volume_ml"]),
        sql_text(item["intro"]),
        sql_text(item["feature"]),
        sql_text(item["brewery"]),
        sql_text(item["address"]),
        sql_text(item["homepage"]),
        sql_array(item["awards"]),
        str(item["sort_order"]),
        sql_number(item["lat"]),
        sql_number(item["lng"]),
        sql_text(item["location_precision"]),
        sql_text_or_null(item["image_url"]),
        sql_text_or_null(item["image_source_url"]),
    ]
    return "  (" + ", ".join(cells) + ")"


def build(items: list[dict]) -> str:
    rows = ",\n".join(row_sql(item) for item in items)
    return f"""-- seed_sools.sql — 제주의 술 {len(items)}건 (내 과제 탐라아라길)
-- 이 파일은 api/tools/make_sool_seed.py 가 supabase/data/jeju-sool-public.csv 에서 만든 것입니다. 직접 고치지 말고 CSV 를 고친 뒤 다시 만드세요.
-- 출처: 공공데이터포털 「한국농수산식품유통공사_전통주정보」 https://www.data.go.kr/data/15048755/fileData.do
-- 003_sools.sql · 004_sool_location_photo.sql 다음에 실행합니다. 표를 비우고 다시 넣으므로 여러 번 실행해도 결과가 같습니다.

begin;

delete from public.sools;

insert into public.sools
  (id, name, kind, abv, volume_ml, intro, feature, brewery, address, homepage, awards, sort_order,
   lat, lng, location_precision, image_url, image_source_url)
values
{rows};

commit;
"""


def build_phones(items: list[dict]) -> str:
    """{술 id: 문의 전화} JSON 글. 번호가 빈 술은 넣지 않습니다."""
    phones = {item["id"]: item["phone"] for item in items if item["phone"]}
    return json.dumps(phones, ensure_ascii=False, indent=2) + "\n"


if __name__ == "__main__":
    items = read_rows()
    TARGET.write_text(build(items), encoding="utf-8", newline="\n")
    PHONES.write_text(build_phones(items), encoding="utf-8", newline="\n")
    print(f"{TARGET.relative_to(ROOT)} · {PHONES.relative_to(ROOT)} 에 {len(items)}건을 썼습니다.")
