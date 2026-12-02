"""제주의 술 40가지의 이름 · 양조장 · 소개 · 특징 · 수상을 영어로 옮겨 api/data/sools_en.json 에 적습니다.

왜 미리 옮겨 두나: 화면을 열 때마다 AI 에 번역을 시키면 느리고, 같은 술이 볼 때마다 다르게 번역됩니다.
한 번 옮긴 결과를 파일로 두고 사람이 읽어 고친 뒤, 서버는 그 파일만 읽습니다(services/sool_i18n.py).

실행(api 폴더에서, api/.env 에 GEMINI_API_KEY 필요):
    python -m tools.translate_sools          # 아직 영어가 없는 술만 옮김(이미 고친 번역은 그대로 둠)
    python -m tools.translate_sools --all    # 전부 다시 옮김
"""

import json
import sys
import time

from services.gemini import AiError, ask_json
from services.sool_i18n import EN_FILE
from tools.make_sool_seed import read_rows

PROMPT = """You translate Korean product data about traditional Jeju liquor into natural English for foreign visitors.
Rules:
- name: keep the product's identity. Romanize Korean words (Revised Romanization), and add a short English gloss in parentheses
  only when it helps (e.g. "Omegi-sul (Jeju millet wine)"). Keep brand words already in English as they are.
- brewery: romanize the brewery name; translate generic words like 농업회사법인 / 영농조합법인 as "Agricultural Corp." etc.
- intro, feature: translate faithfully and fluently. Do not add facts. Keep food names understandable
  (e.g. 갈치조림 → "braised hairtail (galchi-jorim)"). If the Korean text is empty, return an empty string.
- awards: translate each award line, keeping years and competition names (romanize names you are unsure of).
Korean data (JSON):
{data}"""

SCHEMA = {
    "type": "OBJECT",
    "properties": {
        "name": {"type": "STRING"},
        "brewery": {"type": "STRING"},
        "intro": {"type": "STRING"},
        "feature": {"type": "STRING"},
        "awards": {"type": "ARRAY", "items": {"type": "STRING"}},
    },
    "required": ["name", "brewery", "intro", "feature", "awards"],
}


def translate(row: dict) -> dict:
    data = {k: row[k] for k in ("name", "brewery", "intro", "feature", "awards")}
    answer = ask_json(PROMPT.format(data=json.dumps(data, ensure_ascii=False)), SCHEMA, timeout=60)
    # 원본에 수상이 없으면 AI 가 무엇을 돌려주든 빈 목록으로 둡니다(지어낸 수상 막기).
    if not row["awards"]:
        answer["awards"] = []
    return {k: answer.get(k, "") for k in SCHEMA["required"]}


def main(redo_all: bool) -> None:
    table = json.loads(EN_FILE.read_text(encoding="utf-8")) if EN_FILE.exists() else {}
    for row in read_rows():
        if row["id"] in table and not redo_all:
            continue
        try:
            table[row["id"]] = translate(row)
            print("옮김", row["id"], table[row["id"]]["name"])
        except AiError as error:
            print("실패", row["id"], error)  # 다시 실행하면 빠진 것만 옮깁니다
        # 하나 옮길 때마다 저장해서, 중간에 멈춰도 옮긴 것은 남깁니다.
        EN_FILE.parent.mkdir(exist_ok=True)
        EN_FILE.write_text(json.dumps(dict(sorted(table.items())), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        # 무료 키는 1분에 보낼 수 있는 수가 적어(429), 하나 보낼 때마다 쉬어 갑니다.
        # 2026-12-02 처음 돌렸을 때 503(붐빔) · 429(한도)로 모두 실패해 sools_en.json 은 사람이 옮겨 적었습니다.
        time.sleep(6)


if __name__ == "__main__":
    main(redo_all="--all" in sys.argv)
