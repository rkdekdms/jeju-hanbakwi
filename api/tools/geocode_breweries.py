"""양조장 주소를 위도 · 경도로 바꿔 CSV(supabase/data/jeju-sool-public.csv)의 '위도' · '경도' 칸을 채웁니다.

왜 미리 하나: 화면이 열릴 때마다 주소를 좌표로 바꾸면 느리고 외부 서비스에 부담을 줍니다.
한 번 바꿔 CSV → DB 에 넣어 두고, 화면은 서버가 주는 좌표만 씁니다.

OpenStreetMap 의 Nominatim(무료)을 씁니다. 이용 규칙대로 1초에 한 번만 묻습니다.
번지까지 못 찾으면 주소 끝을 한 칸씩 지우며 다시 찾고, 어디까지 찾았는지 '좌표정확도' 칸에 적습니다.
이미 좌표가 있는 줄은 건너뜁니다. 틀린 좌표는 CSV 에서 지우고 다시 실행하거나 직접 고칩니다.

실행 (저장소 폴더에서):  api\\.venv\\Scripts\\python.exe api/tools/geocode_breweries.py
"""

import csv
import re
import time
from pathlib import Path

import httpx

ROOT = Path(__file__).resolve().parents[2]
CSV_PATH = ROOT / "supabase" / "data" / "jeju-sool-public.csv"
NOMINATIM = "https://nominatim.openstreetmap.org/search"


# 원본 주소의 오타. 규칙을 복잡하게 만들지 말고 여기에 한 줄씩 더합니다. (원본 CSV 글은 그대로 둡니다)
CORRECTIONS = {
    "애언로": "애원로",
    "성욱리": "성읍리",
}


def clean_address(address: str) -> str:
    """괄호 · 쉼표 뒤 · 우편번호 · 건물 이름처럼 좌표 찾기에 방해되는 부분을 지웁니다."""
    a = address
    for wrong, right in CORRECTIONS.items():
        a = a.replace(wrong, right)
    a = re.sub(r"\(.*?\)", " ", a)
    a = re.sub(r"(로|길)(\d)", r"\1 \2", a)  # "신례천로46" → "신례천로 46"
    a = re.sub(r"(로)\s+(\d+길)", r"\1\2", a)  # "고산로 2길" → "고산로2길"
    a = re.sub(r"(\d+)번길", r"\1번길", a)
    a = a.split(",")[0]
    a = a.replace("제주특별자치도", "제주").replace("제주도", "제주")
    a = re.sub(r"\s+", " ", a).strip()
    # "도원남로 158번길 36 이시보양조장" 처럼 번지 뒤에 붙은 글자는 버립니다.
    m = re.match(r"^(.*?\d+(-\d+)?)(\s|$)", a)
    return m.group(1) if m else a


def candidates(address: str) -> list[tuple[str, str]]:
    """찾아볼 주소를 자세한 것부터 차례로 만듭니다. → [(주소, 정확도), ...]"""
    words = clean_address(address).split()
    out = []
    for n in range(len(words), 1, -1):
        level = "번지" if n == len(words) and re.search(r"\d", words[-1]) else "동네"
        out.append((" ".join(words[:n]), level))
    return out


def geocode(client: httpx.Client, address: str) -> tuple[str, str, str]:
    for query, level in candidates(address):
        res = client.get(NOMINATIM, params={"q": query, "format": "json", "limit": 1, "countrycodes": "kr"})
        time.sleep(1.1)  # Nominatim 이용 규칙: 1초에 한 번
        data = res.json() if res.status_code == 200 else []
        if data:
            lat, lng = float(data[0]["lat"]), float(data[0]["lon"])
            if 33.0 < lat < 33.7 and 126.0 < lng < 127.0:  # 제주도 안인지 확인
                # 묻는 주소에 번지가 있어도 지도 자료에 그 건물이 없으면 길 · 마을 위치가 돌아옵니다. 돌아온 종류로 적습니다.
                kind = data[0].get("addresstype", "")
                found = "건물" if kind in ("house", "building", "amenity", "shop", "craft") else ("도로" if kind == "road" else "동네")
                return f"{lat:.6f}", f"{lng:.6f}", found if level == "번지" else "동네"
    return "", "", ""


def main() -> None:
    with CSV_PATH.open(encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        fields, rows = reader.fieldnames, list(reader)

    cache: dict[str, tuple[str, str, str]] = {}
    with httpx.Client(timeout=30, headers={"User-Agent": "edu-sample-geocoder/1.0", "Accept-Language": "ko"}) as client:
        for r in rows:
            if r["위도"] and r["경도"]:
                continue
            key = clean_address(r["양조장주소"])
            if key not in cache:
                cache[key] = geocode(client, r["양조장주소"])
                print(key, "→", cache[key] if cache[key][0] else "못 찾음")
            r["위도"], r["경도"], r["좌표정확도"] = cache[key]

    with CSV_PATH.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
