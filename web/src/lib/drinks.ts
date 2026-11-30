// 탐라아라길 술 도감의 임시 데이터와 계산 함수.
// 지금 단계(서버 전)에는 화면이 이 파일을 읽고, 서버가 생기면 같은 모양의 주소(/drinks)로 옮깁니다.
// 맛 단계와 곁들이는 음식은 "예시"입니다. 양조장 공식 설명을 확인한 뒤 바꿔야 합니다.

/** 빚는 방식. 화면에서는 그릇 그림(항아리 · 소줏고리 · 병)으로 보여 줍니다. */
export type DrinkMethod = "ferment" | "distill" | "bottle";

/** 재료 칩에 쓰는 이름. 칩과 데이터가 같은 낱말을 써야 거르기가 맞습니다. */
export const INGREDIENTS = ["좁쌀", "쌀", "감귤"] as const;
export type Ingredient = (typeof INGREDIENTS)[number];

/** 맛 단계: 1(약함) ~ 3(강함) */
export type Level = 1 | 2 | 3;

export type Drink = {
  id: string; // 주소에 쓰는 영문 이름
  name: string;
  kind: string; // 종류(발효주 · 증류주 …)
  method: DrinkMethod;
  ingredients: Ingredient[]; // 거르기용
  ingredientText: string; // 화면에 보이는 재료 설명
  taste: string;
  color: string; // 술 빛깔(그림 색)
  colorName: string;
  levels: { sweet: Level; sour: Level; body: Level; aroma: Level };
  foods: string[]; // 곁들이는 제주 음식(예시)
};

export const DRINKS: Drink[] = [
  {
    id: "omegi",
    name: "오메기술",
    kind: "발효주 · 맑은 술",
    method: "ferment",
    ingredients: ["좁쌀"],
    ingredientText: "좁쌀(오메기떡)",
    taste: "구수한 곡물 향에 새콤한 맛이 겹치고, 끝이 묵직합니다.",
    color: "#c9a66b",
    colorName: "맑은 호박빛",
    levels: { sweet: 2, sour: 2, body: 3, aroma: 3 },
    foods: ["돔베고기", "옥돔구이"],
  },
  {
    id: "gosori",
    name: "고소리술",
    kind: "증류주",
    method: "distill",
    ingredients: ["좁쌀"],
    ingredientText: "오메기술을 소줏고리로 내린 것",
    taste: "맑고 투명하며, 곡물 향이 은근하게 남습니다.",
    color: "#e6e1d6",
    colorName: "투명",
    levels: { sweet: 1, sour: 1, body: 3, aroma: 2 },
    foods: ["갈치구이", "몸국"],
  },
  {
    id: "makgeolli",
    name: "제주 막걸리",
    kind: "발효주 · 탁한 술",
    method: "ferment",
    ingredients: ["쌀", "좁쌀"],
    ingredientText: "쌀 · 좁쌀 등 (양조장마다 다름)",
    taste: "부드럽고 산뜻하며, 탄산이 가볍게 느껴집니다.",
    color: "#ebe5d8",
    colorName: "우윳빛",
    levels: { sweet: 2, sour: 2, body: 2, aroma: 1 },
    foods: ["빙떡", "해물파전"],
  },
  {
    id: "gyul-yakju",
    name: "감귤 약주",
    kind: "발효주 · 맑은 술",
    method: "bottle",
    ingredients: ["쌀", "감귤"],
    ingredientText: "쌀 + 감귤",
    taste: "감귤 껍질 향이 먼저 오고, 산뜻하게 끝납니다.",
    color: "#e0a050",
    colorName: "연한 귤빛",
    levels: { sweet: 2, sour: 3, body: 1, aroma: 3 },
    foods: ["자리물회", "한치회"],
  },
  {
    id: "gyul-fruit",
    name: "감귤 과실주",
    kind: "과실주",
    method: "bottle",
    ingredients: ["감귤"],
    ingredientText: "감귤",
    taste: "감귤의 단맛과 신맛이 또렷합니다.",
    color: "#d98a4e",
    colorName: "귤빛",
    levels: { sweet: 3, sour: 2, body: 1, aroma: 3 },
    foods: ["오메기떡"],
  },
];

/** 맛 막대 이름. 순서가 곧 화면 순서입니다. */
export const TASTE_LABELS: { key: keyof Drink["levels"]; label: string }[] = [
  { key: "sweet", label: "단맛" },
  { key: "sour", label: "신맛" },
  { key: "body", label: "묵직함" },
  { key: "aroma", label: "향" },
];

/** 맛 단계(1~3)를 막대 너비(%)로 바꿉니다. 범위를 벗어나면 1~3 안으로 맞춥니다. */
export function levelToPercent(level: number): number {
  const clamped = Math.min(3, Math.max(1, Math.round(level)));
  return Math.round((clamped / 3) * 100);
}

/** 재료로 거릅니다. 재료를 고르지 않으면(null) 전부 돌려줍니다. */
export function filterByIngredient(drinks: Drink[], ingredient: Ingredient | null): Drink[] {
  if (ingredient === null) return drinks;
  return drinks.filter((d) => d.ingredients.includes(ingredient));
}

/** 주소의 id 로 술 하나를 찾습니다. 없으면 undefined. */
export function findDrink(drinks: Drink[], id: string): Drink | undefined {
  return drinks.find((d) => d.id === id);
}
