"""더술닷컴 상품 사진을 web/public/images/products/ 에 내려받습니다. (학습용 · git 에 올리지 않음)

왜 git 에 안 올리나: 상품 사진의 저작권은 양조장(더술닷컴 등록)에 있습니다. 내 PC 에서 화면을 확인하는 데만 씁니다.
사진이 없는 PC 에서는 화면이 갈래 사진(위키미디어 공용)을 대신 보여 줍니다.

CSV(supabase/data/jeju-sool-public.csv)의 '더술상품ID' 칸을 보고 받고, 받은 파일 이름을 '사진파일' 칸에 적습니다.
이미 받은 사진은 건너뜁니다(파일 이름만 다시 적습니다).
실행 (저장소 폴더에서):  api\\.venv\\Scripts\\python.exe api/tools/fetch_product_photos.py
"""

import csv
import time
from pathlib import Path

import httpx

ROOT = Path(__file__).resolve().parents[2]
CSV_PATH = ROOT / "supabase" / "data" / "jeju-sool-public.csv"
PHOTO_DIR = ROOT / "web" / "public" / "images" / "products"
IMAGE_URL = "https://thesool.com/common/imageView.do?targetId={pid}&targetNm=PRODUCT"
EXT = {"image/jpeg": ".jpg", "image/png": ".png", "image/webp": ".webp"}


def main() -> None:
    PHOTO_DIR.mkdir(parents=True, exist_ok=True)
    with CSV_PATH.open(encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        fields, rows = reader.fieldnames, list(reader)
    with httpx.Client(timeout=30, headers={"User-Agent": "edu-sample/1.0"}) as client:
        for r in rows:
            sool_id, pid = f"jeju-{int(r['번호']):03d}", r["더술상품ID"]
            existing = sorted(PHOTO_DIR.glob(f"{sool_id}.*"))
            if existing:
                r["사진파일"] = existing[0].name
                continue
            if not pid:
                continue
            res = client.get(IMAGE_URL.format(pid=pid))
            ext = EXT.get(res.headers.get("content-type", "").split(";")[0])
            if res.status_code != 200 or ext is None:
                print(f"{sool_id} 실패 ({res.status_code})")
                continue
            (PHOTO_DIR / f"{sool_id}{ext}").write_bytes(res.content)
            r["사진파일"] = f"{sool_id}{ext}"
            print(f"{sool_id} 받음")
            time.sleep(0.5)  # 상대 서버에 부담을 주지 않도록 천천히

    with CSV_PATH.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
