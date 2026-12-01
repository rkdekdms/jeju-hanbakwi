"""상품 사진의 배경을 지워(누끼) 투명 PNG 로 만듭니다. (학습용 · 사진은 git 에 올리지 않음)

왜: 더술닷컴 사진은 흰 배경 · 회색 배경 · 실내 사진이 섞여 있어, 어두운 카드 위에 놓으면 네모 상자가 보입니다.
배경을 지우면 병만 카드 위에 떠 있어 40장이 한 벌처럼 보입니다.

어떻게: rembg(사진에서 물체만 골라내는 AI 모델, 내 PC 에서 돌아감)로 '어디가 병인가'를 받고, 병 둘레의 빈칸을 잘라냅니다.
모델이 틀리는 사진(투명 유리병 · 흰 상표)은 규칙을 복잡하게 하지 않고 아래 FIXES 표에 한 줄 더해 고칩니다.

- 원본은 web/public/images/products/original/ 로 옮겨 두고, 결과는 products/jeju-001.png 처럼 씁니다.
- CSV(supabase/data/jeju-sool-public.csv)의 '사진파일' 칸을 새 PNG 이름으로 바꿉니다. 그다음 make_sool_seed.py 를 다시 실행하세요.
- 이미 original/ 에 있는 사진은 원본에서 다시 만듭니다(여러 번 실행해도 결과가 같음).

준비 (저장소 폴더에서, 서버 가상환경과 따로 둡니다 — 모델 라이브러리가 커서):
  py -3.12 -m venv api/tools/.venv
  api\\tools\\.venv\\Scripts\\python.exe -m pip install -r api/tools/requirements-photo.txt
실행:
  api\\tools\\.venv\\Scripts\\python.exe api/tools/cut_product_backgrounds.py
처음 실행할 때 모델 파일(약 180MB)을 한 번 내려받습니다.
"""

import csv
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw
from rembg import new_session, remove

ROOT = Path(__file__).resolve().parents[2]
CSV_PATH = ROOT / "supabase" / "data" / "jeju-sool-public.csv"
PHOTO_DIR = ROOT / "web" / "public" / "images" / "products"
ORIGINAL_DIR = PHOTO_DIR / "original"
MAX_SIDE = 900  # 카드 사진 칸은 세로 256px 남짓이라 이보다 크면 파일만 무거워집니다
MODEL = "isnet-general-use"  # 상품 사진처럼 물체가 또렷한 사진에 잘 맞는 모델
MARGIN = 8  # 잘라낼 때 병 둘레에 남길 여백(px)

# 모델이 틀린 사진만 고치는 표. 사진을 눈으로 보고 한 줄씩 더합니다.
#   "white-fill": 흰 배경을 가장자리부터 채워 찾은 결과를 더함 — 투명 유리병을 모델이 지워 버릴 때
#   "solid":      병 윤곽 안을 모두 채움 — 흰 상표가 뚫릴 때(병 하나만 있는 사진에만)
FIXES = {
    "jeju-012": "white-fill",  # 투명 유리병이 상표만 남고 사라짐
    "jeju-028": "solid",  # 흰 상표 부분이 뚫림
}


def original_of(sool_id: str) -> Path | None:
    """원본을 찾습니다. 처음이면 products/ 의 사진을 original/ 로 옮깁니다."""
    kept = sorted(ORIGINAL_DIR.glob(f"{sool_id}.*"))
    if kept:
        return kept[0]
    found = sorted(PHOTO_DIR.glob(f"{sool_id}.*"))
    if not found:
        return None
    target = ORIGINAL_DIR / found[0].name
    found[0].rename(target)
    return target


def white_fill_mask(image: Image.Image) -> Image.Image:
    """가장자리의 밝은 칸에서 물감 붓듯 배경을 채우고, 채워지지 않은 곳(=병)을 흰색으로 돌려줍니다.
    병 둘레엔 보통 옅은 테두리가 있어 채우기가 투명한 병 안으로 새지 않습니다."""
    canvas = image.convert("RGB")
    w, h = canvas.size
    mark = (1, 254, 3)  # 사진에 거의 없는 색으로 배경을 칠합니다
    edge = [(x, y) for x in range(0, w, 4) for y in (0, h - 1)] + [(x, y) for y in range(0, h, 4) for x in (0, w - 1)]
    for xy in edge:
        pixel = canvas.getpixel(xy)
        if pixel != mark and min(pixel) > 225:
            ImageDraw.floodfill(canvas, xy, mark, thresh=12)
    r, g, b = canvas.split()
    is_mark = ImageChops.multiply(
        ImageChops.multiply(r.point(lambda v: 255 if v == mark[0] else 0), g.point(lambda v: 255 if v == mark[1] else 0)),
        b.point(lambda v: 255 if v == mark[2] else 0),
    )
    return ImageChops.invert(is_mark)


def solid_fill(alpha: Image.Image) -> Image.Image:
    """병은 볼록한 모양이라, 세로줄마다 위 끝~아래 끝을 채운 뒤 가로줄마다 왼쪽 끝~오른쪽 끝을 채웁니다.
    상표 한쪽이 통째로 빠져도 어깨와 바닥이 남아 있으면 세로 채우기로 되살아납니다."""
    filled = alpha.copy()
    px = filled.load()
    w, h = filled.size
    for x in range(w):
        ys = [y for y in range(h) if px[x, y] > 128]
        for y in range(ys[0], ys[-1] + 1) if ys else ():
            px[x, y] = 255
    for y in range(h):
        xs = [x for x in range(w) if px[x, y] > 128]
        for x in range(xs[0], xs[-1] + 1) if xs else ():
            px[x, y] = 255
    return filled


def cut(sool_id: str, path: Path, session) -> Image.Image:
    image = Image.open(path).convert("RGBA")
    image.thumbnail((MAX_SIDE, MAX_SIDE))
    corner = image.getpixel((0, 0))[3] < 16 and image.getpixel((image.width - 1, image.height - 1))[3] < 16
    if corner and sool_id not in FIXES:
        result = image  # 이미 누끼 사진이면 원본의 투명도를 그대로 씁니다
    else:
        # 모델에게서는 투명도(어디가 병인가)만 받고, 색은 원본에서 가져옵니다.
        # (모델 결과 그림은 지운 곳의 색을 검정으로 바꿔 두어, 투명도를 되살리면 검게 보입니다)
        alpha = remove(image, session=session, only_mask=True)
        fix = FIXES.get(sool_id)
        if fix == "white-fill":
            alpha = ImageChops.lighter(alpha, white_fill_mask(image))
        elif fix == "solid":
            alpha = solid_fill(alpha)
        result = image.copy()
        result.putalpha(alpha)
    # 남은 병 둘레만 잘라내, 카드에서 병이 칸을 꽉 채우게 합니다.
    box = result.getchannel("A").point(lambda a: 255 if a > 16 else 0).getbbox()
    if box is None:  # 아무것도 못 찾았으면 원본을 그대로 씁니다
        return image
    left, top, right, bottom = box
    return result.crop((
        max(left - MARGIN, 0),
        max(top - MARGIN, 0),
        min(right + MARGIN, result.width),
        min(bottom + MARGIN, result.height),
    ))


def main() -> None:
    ORIGINAL_DIR.mkdir(parents=True, exist_ok=True)
    with CSV_PATH.open(encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        fields, rows = reader.fieldnames, list(reader)

    session = new_session(MODEL)
    for r in rows:
        sool_id = f"jeju-{int(r['번호']):03d}"
        source = original_of(sool_id)
        if source is None:
            print(f"{sool_id} 사진 없음 — fetch_product_photos.py 를 먼저 실행하세요")
            continue
        cut(sool_id, source, session).save(PHOTO_DIR / f"{sool_id}.png", optimize=True)
        r["사진파일"] = f"{sool_id}.png"
        print(f"{sool_id} 누끼 완료")

    with CSV_PATH.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
