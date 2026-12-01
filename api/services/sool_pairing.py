"""음식 이름 → 어울리는 제주 술 추천. (GET /sools/pairing)

왜 AI 없이 하나: 공공데이터의 '특징' 칸에 "갈치조림, 흑돼지주물럭"처럼 어울리는 음식이 이미 적혀 있습니다.
그 글을 읽어 고르면 같은 음식에 늘 같은 답이 나오고, 왜 골랐는지 이유도 그대로 보여 줄 수 있습니다.

고르는 순서 (docs/api.md 의 약속):
  1) 바로 언급(2점): 특징에 음식 이름이 그대로 나옴. 띄어쓰기는 무시합니다.
  2) 같은 음식 갈래(1점): 음식이 속한 갈래(아래 FOOD_FAMILIES)의 다른 음식이 특징에 나옴.
갈래 표가 틀리거나 모자라면 규칙을 고치지 말고 표에 단어를 한 줄 더합니다.
"""

import re

# 음식 갈래 → 그 갈래로 보는 낱말. 특징 글과 사용자가 친 음식 이름 양쪽에 같은 표를 씁니다.
# 한 글자 낱말은 낱말 전체가 그 글자일 때만 맞다고 봅니다("좋게"의 게, "완전"의 전은 음식이 아님).
# 다만 SUFFIX_FOODS 의 글자는 낱말 끝에 와도 맞다고 봅니다("방어회", "생선회").
FOOD_FAMILIES: dict[str, list[str]] = {
    "해산물": ["회", "생선", "해산물", "초밥", "캘리포니아롤", "방어", "광어", "고등어", "갈치", "삼치", "참치",
             "전복", "문어", "소라", "새우", "딱새우", "게", "꽃게", "대게", "찐게", "게장", "굴", "굴찜", "성게", "낙지",
             "오징어", "조개", "해물", "물회"],
    "돼지고기": ["돼지", "흑돼지", "삼겹살", "수육", "보쌈", "족발", "제육", "두루치기", "하몽", "순대", "돈까스"],
    "소고기": ["소고기", "육회", "갈비", "스테이크", "샤브샤브", "불고기", "육류"],
    "닭 · 오리": ["닭", "치킨", "닭강정", "오리", "삼계탕"],
    "매콤한 음식": ["매콤", "매운", "불닭", "볶음", "김치", "떡볶이", "칠리", "양념"],
    "치즈 · 디저트": ["치즈", "초콜릿", "초콜렛", "크래커", "카나페", "견과", "케이크", "과자"],
    "양식": ["파스타", "샐러드", "피자", "카나페", "스테이크"],
    "보양식": ["삼계탕", "보양", "백숙", "장어"],
    "전 · 부침": ["전", "전병", "부침개", "파전", "김치전", "해물전", "육전", "동태전", "묵", "도토리묵"],
}

SUFFIX_FOODS = {"회"}
MAX_FOOD_LENGTH = 30


def _squash(text: str) -> str:
    """띄어쓰기를 지워 '광어 회'와 '광어회'를 같게 봅니다."""
    return re.sub(r"\s+", "", text)


def _words(text: str) -> list[str]:
    """글을 낱말로 자릅니다. 쉼표 · 마침표 · 띄어쓰기 등에서 끊습니다."""
    return [w for w in re.split(r"[^0-9A-Za-z가-힣]+", text) if w]


def _has_food(word: str, food: str) -> bool:
    if len(food) == 1:
        return word == food or (food in SUFFIX_FOODS and word.endswith(food))
    return food in word


def families_of(food: str) -> list[str]:
    """음식 이름이 속한 갈래들. 예: '광어회' → ['해산물'], '양념치킨' → ['닭 · 오리', '매콤한 음식']."""
    words = _words(food) or [food]
    return [
        family
        for family, foods in FOOD_FAMILIES.items()
        if any(_has_food(w, f) for w in words for f in foods)
    ]


def _family_hit(feature_words: list[str], family: str) -> str | None:
    """특징 글에 그 갈래의 음식이 나오면, 처음 나온 음식 낱말을 돌려줍니다(이유 문장에 씀)."""
    for word in feature_words:
        if any(_has_food(word, f) for f in FOOD_FAMILIES[family]):
            return word
    return None


def recommend(food: str, sools: list[dict]) -> dict:
    """sools(목록 순서 그대로)에서 food 에 어울리는 술을 점수 순으로 고릅니다."""
    food = food.strip()
    wanted = _squash(food)
    families = families_of(food)

    picked = []
    for order, sool in enumerate(sools):
        feature = sool.get("feature") or ""
        if wanted and wanted in _squash(feature):
            picked.append((2, order, sool, f"직접 언급: {food}"))
            continue
        words = _words(feature)
        for family in families:
            hit = _family_hit(words, family)
            if hit:
                # "해산물: 해산물"처럼 같은 말이 겹치면 한 번만 씁니다.
                picked.append((1, order, sool, family if hit == family else f"{family}: {hit}"))
                break

    picked.sort(key=lambda p: (-p[0], p[1]))
    items = [{"sool": sool, "score": score, "reason": reason} for score, _, sool, reason in picked]
    return {"food": food, "families": families, "items": items, "total": len(items)}
