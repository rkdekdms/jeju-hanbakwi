"""취향(도수 · 맛 · 재료)으로 술 고르기. (GET /sools/taste)

왜 규칙으로: 공공데이터의 소개 글 · 특징에 "달콤", "상큼", "감귤"처럼 맛과 재료가 적혀 있습니다.
그 낱말을 찾으면 같은 답에 늘 같은 결과가 나오고, 왜 골랐는지도 그대로 보여 줄 수 있습니다.
낱말이 모자라거나 틀리면 규칙을 고치지 말고 아래 표에 한 줄 더합니다. 점수 약속은 docs/api.md 에 있습니다.
"""

from enum import Enum

MAX_PICKS = 3  # 가장 잘 맞는 3가지만


class Strength(str, Enum):
    light = "light"
    medium = "medium"
    strong = "strong"


class Taste(str, Enum):
    sweet = "sweet"
    sour = "sour"
    bitter = "bitter"
    clean = "clean"


class Scent(str, Enum):
    citrus = "citrus"
    grain = "grain"
    herb = "herb"
    any = "any"


# 도수 구간: 40가지가 13 · 13 · 14로 고르게 나뉘는 경계(13도, 25도). 1도 미만은 원본 오류로 보고 뺍니다.
STRENGTH_RANGE = {Strength.light: (1, 13), Strength.medium: (13, 25), Strength.strong: (25, 100)}
STRENGTH_LABEL = {Strength.light: "가볍게", Strength.medium: "적당히", Strength.strong: "진하게"}
STRENGTH_ORDER = [Strength.light, Strength.medium, Strength.strong]

# 맛 → 소개 글에서 찾을 낱말
TASTE_WORDS = {
    Taste.sweet: ["단맛", "달콤", "달달", "달고", "단 맛", "감미", "꿀"],
    Taste.sour: ["새콤", "상큼", "산미", "시트러스", "산뜻", "상쾌"],
    Taste.bitter: ["쌉쌀", "쓴맛", "묵직", "진한", "깊은", "강렬", "뜨겁"],
    Taste.clean: ["깔끔", "담백", "부드러", "목넘김", "목 넘김", "드라이", "청량", "깨끗"],
}
# 맛 → 잘 맞는 주종(주종 이름의 앞부분)
TASTE_KINDS = {
    Taste.sweet: ["리큐르", "과실주"],
    Taste.sour: ["과실주", "탁주"],
    Taste.bitter: ["증류주"],
    Taste.clean: ["증류주", "약주"],
}

# 재료 · 향 → 소개 글에서 찾을 낱말
SCENT_WORDS = {
    Scent.citrus: ["감귤", "귤", "한라봉", "천혜향", "만다린", "레몬", "유자", "시트러스", "청귤", "키위", "과일"],
    Scent.grain: ["좁쌀", "오메기", "쌀", "보리", "메밀", "누룩", "고소리"],
    Scent.herb: ["꽃", "동백", "약재", "인삼", "야관문", "허브", "솔잎", "커피", "녹차", "쑥"],
    Scent.any: [],
}


def _band(abv: float | None) -> Strength | None:
    if abv is None:
        return None
    for strength, (low, high) in STRENGTH_RANGE.items():
        if low <= abv < high:
            return strength
    return None


def _first_word(text: str, words: list[str]) -> str | None:
    return next((w for w in words if w in text), None)


def score_sool(sool: dict, strength: Strength, taste: Taste, scent: Scent) -> tuple[int, list[str]]:
    """술 하나의 점수와, 점수를 받은 까닭(화면에 보여 줄 글)."""
    score, reasons = 0, []
    text = f"{sool.get('intro') or ''} {sool.get('feature') or ''}"

    band = _band(sool.get("abv"))
    if band is not None:
        gap = abs(STRENGTH_ORDER.index(band) - STRENGTH_ORDER.index(strength))
        if gap == 0:
            score += 3
            reasons.append(f"도수 {sool['abv']:g}도({STRENGTH_LABEL[strength]})")
        elif gap == 1:
            score += 1

    word = _first_word(text, TASTE_WORDS[taste])
    if word:
        score += 2
        reasons.append(f"소개 글에 '{word}'")
    if any(sool.get("kind", "").startswith(k) for k in TASTE_KINDS[taste]):
        score += 1

    word = _first_word(text, SCENT_WORDS[scent])
    if word:
        score += 2
        reasons.append(f"재료: {word}")

    return score, reasons


def recommend_by_taste(sools: list[dict], strength: Strength, taste: Taste, scent: Scent) -> dict:
    """점수가 높은 술부터 3가지까지. 같은 점수는 목록 순서, 0점은 뺍니다."""
    scored = []
    for order, sool in enumerate(sools):
        score, reasons = score_sool(sool, strength, taste, scent)
        if score > 0:
            scored.append((score, order, sool, reasons))
    scored.sort(key=lambda x: (-x[0], x[1]))
    items = [{"sool": sool, "score": score, "reasons": reasons} for score, _, sool, reasons in scored[:MAX_PICKS]]
    return {"items": items, "total": len(items)}
