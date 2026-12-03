// 경험하기 화면 아래의 "제주 술 칵테일 레시피"(임시 데이터, 경험하기 체험 목록과 같은 방식).
// 바텐더 · 호텔이 언론에 공개한 배합만 옮깁니다. 분량은 원문 숫자 그대로, 만드는 순서는 우리 말로 다시 썼고 원문 링크를 꼭 보여 줍니다.
// 과제 조건 때문에 문구는 술을 권하지 않고 재료 · 사람 · 과정을 설명하는 말로만 씁니다.
// 영어판(COCKTAILS_EN)은 같은 순서 · 같은 분량 · 같은 링크를 영어로만 옮긴 것입니다. 한쪽을 고치면 다른 쪽도 고칩니다(테스트가 확인).
import type { Lang } from "./lang";

export type CocktailIngredient = {
  name: string;
  amount: string; // 원문 그대로(예: "20ml", "10~15ml")
};

export type Cocktail = {
  name: string; // 칵테일 이름(원문에 이름이 없으면 재료로 붙인 이름 — note 에 적음)
  base: string; // 바탕이 되는 제주 술
  by: string; // 만든 사람 · 곳
  ingredients: CocktailIngredient[];
  steps: string[]; // 만드는 순서(우리 말로 다시 씀)
  glass: string; // 잔. 원문에 없으면 ""
  note: string; // 원문과 다르게 읽힐 수 있는 점. 없으면 ""
  source: { outlet: string; date: string; url: string }; // 실린 곳 · 날짜 · 원문 주소
};

/** 원문을 확인한 날 */
export const COCKTAILS_CHECKED = "2026-12-03";

const GQ = { outlet: "GQ Korea", date: "2023-01-25", url: "https://www.gqkorea.co.kr/?p=210509" };
const KHAN = { outlet: "경향신문", date: "2022-02-24", url: "https://www.khan.co.kr/article/202202241401001" };
const KHAN_EN = { ...KHAN, outlet: "Kyunghyang Shinmun" };

export const COCKTAILS: Cocktail[] = [
  {
    name: "고소리술 네그로니 하이볼",
    base: "고소리술",
    by: "BAR ZEST 김도형 바텐더",
    ingredients: [
      { name: "고소리술", amount: "20ml" },
      { name: "캄파리", amount: "20ml" },
      { name: "스위트 버무스", amount: "20ml" },
      { name: "토닉 워터", amount: "60ml" },
      { name: "천혜향 주스", amount: "60ml" },
    ],
    steps: [
      "롱 글라스에 얼음을 가득 채웁니다.",
      "고소리술 · 캄파리 · 스위트 버무스를 붓습니다.",
      "토닉 워터를 더합니다.",
      "천혜향 주스를 맨 위에 살며시 얹어 층을 냅니다.",
    ],
    glass: "롱 글라스",
    note: "원문에는 칵테일 이름이 따로 없어, 원문의 설명(고소리술 네그로니에 탄산을 더한 하이볼)을 따라 이름을 붙였습니다.",
    source: GQ,
  },
  {
    name: "제주 슬링",
    base: "허벅술",
    by: "그랜드 하얏트 제주",
    ingredients: [
      { name: "허벅술", amount: "90ml" },
      { name: "드라이 진", amount: "10~15ml" },
      { name: "쿠앵트로", amount: "15ml" },
      { name: "베네딕틴", amount: "7.5ml" },
      { name: "파인애플 주스", amount: "30ml" },
      { name: "레몬 주스", amount: "15ml" },
      { name: "그레나딘 시럽", amount: "15ml" },
    ],
    steps: ["모든 재료를 셰이커에 넣습니다.", "흔들어 고루 섞은 뒤 잔에 따릅니다."],
    glass: "",
    note: "기사 본문은 '한라산 소주 칵테일'로 소개하지만 배합표에는 허벅술로 적혀 있어 배합표를 따랐습니다.",
    source: KHAN,
  },
  {
    name: "제주 마가리타",
    base: "허벅술",
    by: "그랜드 하얏트 제주",
    ingredients: [
      { name: "허벅술", amount: "90ml" },
      { name: "쿠앵트로", amount: "15ml" },
      { name: "라임 주스", amount: "15ml" },
      { name: "그레나딘 시럽", amount: "15ml" },
    ],
    steps: ["모든 재료를 고루 섞습니다. (원문에는 섞는 방법이 따로 적혀 있지 않습니다)"],
    glass: "",
    note: "기사 본문은 '한라산 소주 칵테일'로 소개하지만 배합표에는 허벅술로 적혀 있어 배합표를 따랐습니다.",
    source: KHAN,
  },
];

// 영어 화면용. 분량 · 링크 · 날짜는 한국어판과 똑같이 둡니다.
export const COCKTAILS_EN: Cocktail[] = [
  {
    name: "Gosori-sul Negroni Highball",
    base: "Gosori-sul",
    by: "Bartender Kim Do-hyung, BAR ZEST",
    ingredients: [
      { name: "Gosori-sul", amount: "20ml" },
      { name: "Campari", amount: "20ml" },
      { name: "Sweet vermouth", amount: "20ml" },
      { name: "Tonic water", amount: "60ml" },
      { name: "Cheonhyehyang (citrus) juice", amount: "60ml" },
    ],
    steps: [
      "Fill a long glass with ice.",
      "Pour in the Gosori-sul, Campari and sweet vermouth.",
      "Add the tonic water.",
      "Gently float the cheonhyehyang juice on top to make a layer.",
    ],
    glass: "Long glass",
    note: "The source gives no name, so we named it after its description (a Gosori-sul Negroni topped with soda).",
    source: GQ,
  },
  {
    name: "Jeju Sling",
    base: "Heobeok-sul",
    by: "Grand Hyatt Jeju",
    ingredients: [
      { name: "Heobeok-sul", amount: "90ml" },
      { name: "Dry gin", amount: "10~15ml" },
      { name: "Cointreau", amount: "15ml" },
      { name: "Bénédictine", amount: "7.5ml" },
      { name: "Pineapple juice", amount: "30ml" },
      { name: "Lemon juice", amount: "15ml" },
      { name: "Grenadine syrup", amount: "15ml" },
    ],
    steps: ["Put all the ingredients in a shaker.", "Shake until well mixed, then pour into a glass."],
    glass: "",
    note: "The article calls these 'Hallasan soju cocktails', but its recipe lists Heobeok-sul, so we followed the recipe.",
    source: KHAN_EN,
  },
  {
    name: "Jeju Margarita",
    base: "Heobeok-sul",
    by: "Grand Hyatt Jeju",
    ingredients: [
      { name: "Heobeok-sul", amount: "90ml" },
      { name: "Cointreau", amount: "15ml" },
      { name: "Lime juice", amount: "15ml" },
      { name: "Grenadine syrup", amount: "15ml" },
    ],
    steps: ["Mix all the ingredients well. (The source does not say how to mix them.)"],
    glass: "",
    note: "The article calls these 'Hallasan soju cocktails', but its recipe lists Heobeok-sul, so we followed the recipe.",
    source: KHAN_EN,
  },
];

/** 언어에 맞는 레시피 목록 */
export function cocktailsFor(lang: Lang): Cocktail[] {
  return lang === "en" ? COCKTAILS_EN : COCKTAILS;
}
