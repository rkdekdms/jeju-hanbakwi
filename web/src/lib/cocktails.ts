// 추천 화면 아래 "제주 술로 만드는 홈 칵테일"의 임시 데이터.
// 우리 목록(공공데이터 전통주 40가지)에 있는 제주 술 하나를 바탕으로, 집에서 흔한 재료만 더하는 간단한 배합입니다.
// 양조장 공식 레시피가 아니라 널리 알려진 칵테일 모양(토닉 · 하이볼 · 밀크 · 선라이즈)에 제주 술을 넣은 학습용 배합이라
// 화면에도 그렇게 적습니다. 분량은 "잔에 붓는 비율"(예: 1 : 3)입니다.
// 앱 app/lib/cocktails.dart 와 같은 내용입니다. 한쪽을 고치면 다른 쪽도 고칩니다.
import type { Lang } from "./lang";

export type Cocktail = {
  name: string; // 칵테일 이름
  style: string; // 어떤 칵테일 모양을 따랐는지(영문, 그림 위 작은 글씨)
  soolId: string; // 바탕 술의 id(목록의 jeju-0NN). 사진도 이 id 로 찾습니다
  soolName: string; // 바탕 술 이름 · 양조장(목록에 적힌 그대로)
  ingredients: string[]; // 재료와 비율
  method: string; // 만드는 법 한두 줄
  tip: string; // 바꿔 볼 것 · 주의할 것
};

export const COCKTAILS: Cocktail[] = [
  {
    name: "고소리 토닉",
    style: "Gin & Tonic",
    soolId: "jeju-030",
    soolName: "고소리술 · 제주샘주",
    ingredients: ["고소리술 1", "토닉워터 3", "얼음", "레몬 슬라이스"],
    method: "얼음을 채운 잔에 고소리술을 붓고, 토닉워터를 천천히 부은 뒤 레몬을 올립니다.",
    tip: "레몬 대신 귤 껍질을 비틀어 넣으면 제주 향이 납니다.",
  },
  {
    name: "감귤 하이볼",
    style: "Highball",
    soolId: "jeju-007",
    soolName: "제주 감귤주 · 시트러스",
    ingredients: ["제주 감귤주 1", "탄산수 4", "얼음", "귤 슬라이스"],
    method: "얼음 잔에 감귤주를 붓고 탄산수를 채운 뒤 한 번만 가볍게 젓습니다.",
    tip: "50도라 탄산수를 넉넉히 넣습니다. 진저에일로 바꿔도 됩니다.",
  },
  {
    name: "혼디 스프리츠",
    style: "Spritz",
    soolId: "jeju-008",
    soolName: "혼디주 · 시트러스",
    ingredients: ["혼디주 2", "탄산수 1", "얼음", "귤 한 조각"],
    method: "와인잔에 얼음을 넣고 혼디주와 탄산수를 차례로 부은 뒤 귤을 띄웁니다.",
    tip: "술과 잔을 미리 차갑게 해 두면 탄산이 오래갑니다.",
  },
  {
    name: "귀감 선라이즈",
    style: "Tequila Sunrise",
    soolId: "jeju-002",
    soolName: "귀감 · 시트러스",
    ingredients: ["귀감 1", "감귤 주스 2", "석류 시럽(그레나딘) 0.5", "얼음"],
    method: "얼음 잔에 귀감 → 감귤 주스 순으로 붓고, 시럽을 마지막에 넣으면 아래로 가라앉아 노을빛이 됩니다.",
    tip: "젓지 않아야 두 가지 색이 남습니다.",
  },
  {
    name: "몬순 커피 밀크",
    style: "Kahlua Milk",
    soolId: "jeju-012",
    soolName: "제주몬순커피주 · 제주커피수목원",
    ingredients: ["제주몬순커피주 1", "우유 3", "얼음"],
    method: "얼음 잔에 커피주를 붓고 우유를 천천히 부어 두 층을 만듭니다.",
    tip: "우유 대신 생크림을 조금 섞으면 더 진합니다.",
  },
  {
    name: "연하 막걸리 라떼",
    style: "Makgeolli Latte",
    soolId: "jeju-009",
    soolName: "연하 · 이시보 양조장",
    ingredients: ["연하 1", "우유 1", "꿀 1작은술", "얼음"],
    method: "연하를 살살 흔들어 섞은 뒤, 우유 · 꿀과 함께 잔에 붓고 젓습니다.",
    tip: "탁주라 가라앉아 있으니 병을 거꾸로 한 번 뒤집어 섞어 씁니다.",
  },
];

export const COCKTAILS_EN: Cocktail[] = [
  {
    name: "Gosori Tonic",
    style: "Gin & Tonic",
    soolId: "jeju-030",
    soolName: "Gosori-sul · Jeju Saemju",
    ingredients: ["Gosori-sul 1", "Tonic water 3", "Ice", "Lemon slice"],
    method: "Pour Gosori-sul over ice, top slowly with tonic water and add the lemon.",
    tip: "Twist a tangerine peel instead of lemon for a Jeju aroma.",
  },
  {
    name: "Tangerine Highball",
    style: "Highball",
    soolId: "jeju-007",
    soolName: "Jeju Gamgyulju · Citrus",
    ingredients: ["Jeju Gamgyulju 1", "Soda water 4", "Ice", "Tangerine slice"],
    method: "Pour the tangerine spirit over ice, fill with soda water and stir once, gently.",
    tip: "It is 50% ABV, so be generous with soda. Ginger ale works too.",
  },
  {
    name: "Hondi Spritz",
    style: "Spritz",
    soolId: "jeju-008",
    soolName: "Hondiju · Citrus",
    ingredients: ["Hondiju 2", "Soda water 1", "Ice", "Tangerine wedge"],
    method: "Fill a wine glass with ice, pour Hondiju then soda water and float the tangerine.",
    tip: "Chill the wine and glass first so the bubbles last longer.",
  },
  {
    name: "Gwigam Sunrise",
    style: "Tequila Sunrise",
    soolId: "jeju-002",
    soolName: "Gwigam · Citrus",
    ingredients: ["Gwigam 1", "Tangerine juice 2", "Grenadine 0.5", "Ice"],
    method: "Pour Gwigam then tangerine juice over ice. Add the syrup last so it sinks into a sunset.",
    tip: "Do not stir, or the two colors will mix.",
  },
  {
    name: "Monsoon Coffee Milk",
    style: "Kahlua Milk",
    soolId: "jeju-012",
    soolName: "Jeju Monsoon Coffee Liqueur · Jeju Coffee Arboretum",
    ingredients: ["Monsoon coffee liqueur 1", "Milk 3", "Ice"],
    method: "Pour the coffee liqueur over ice and add milk slowly to make two layers.",
    tip: "Mix in a little cream instead of some milk for a richer drink.",
  },
  {
    name: "Yeonha Makgeolli Latte",
    style: "Makgeolli Latte",
    soolId: "jeju-009",
    soolName: "Yeonha · Isibo Brewery",
    ingredients: ["Yeonha 1", "Milk 1", "Honey 1 tsp", "Ice"],
    method: "Gently mix the makgeolli, then pour it into a glass with milk and honey and stir.",
    tip: "The sediment settles, so turn the bottle upside down once before pouring.",
  },
];

/** 언어에 맞는 칵테일 목록 */
export function cocktailsFor(lang: Lang): Cocktail[] {
  return lang === "en" ? COCKTAILS_EN : COCKTAILS;
}

/**
 * 칵테일 카드의 바탕 술 사진. 병만 크게 보이도록 다듬은 누끼를 /images/cocktails/ 에 둡니다(git 제외, 배포 때만 올림).
 * 그 파일이 없으면(다른 PC · 배포 전) 목록과 같은 상품 사진(cocktailFallbackPhoto)을 씁니다.
 */
export function cocktailPhoto(c: Cocktail): string {
  return `/images/cocktails/${c.soolId}.png`;
}

export function cocktailFallbackPhoto(c: Cocktail): string {
  return `/images/products/${c.soolId}.png`;
}
