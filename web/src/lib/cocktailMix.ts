// 추천 화면 "홈 칵테일"의 조합 놀이: 술 1 + 섞을 것 1 + 마무리 1 을 고르면 잔 색이 바뀌고 결과가 나옵니다.
// AI 없이 정해 둔 표로만 계산합니다(지어낸 배합은 비율이 틀리거나 독할 수 있어 쓰지 않음).
// 정답 조합은 cocktails.ts 의 6가지 레시피뿐이고, 선택지도 그 레시피 재료에서 뽑은 고정 목록입니다.
// 앱 app/lib/cocktail_mix.dart 와 같은 내용입니다. 한쪽을 고치면 다른 쪽도 고칩니다.
import type { Cocktail } from "./cocktails";

export const MIXERS = ["tonic", "soda", "juice", "milk"] as const;
export type Mixer = (typeof MIXERS)[number];

export const FINISHES = ["lemon", "tangerine", "grenadine", "honey", "ice"] as const;
export type Finish = (typeof FINISHES)[number];

/** 잔 그림에 칠하는 색 이름. 실제 값은 globals.css 의 --color-drink-* 한 곳에만 둡니다. */
export type DrinkColor = "clear" | "citrus" | "milk" | "coffee" | "sunset";

/** 레시피마다 정답 조합(바탕 술 id → 섞을 것 · 마무리). cocktails.ts 재료와 같아야 합니다(테스트로 확인). */
export const RECIPE_MIX: Record<string, { mixer: Mixer; finish: Finish }> = {
  "jeju-030": { mixer: "tonic", finish: "lemon" }, // 고소리 토닉
  "jeju-007": { mixer: "soda", finish: "tangerine" }, // 감귤 하이볼
  "jeju-008": { mixer: "soda", finish: "tangerine" }, // 혼디 스프리츠
  "jeju-002": { mixer: "juice", finish: "grenadine" }, // 귀감 선라이즈
  "jeju-012": { mixer: "milk", finish: "ice" }, // 몬순 커피 밀크
  "jeju-009": { mixer: "milk", finish: "honey" }, // 연하 막걸리 라떼
};

/** 술만 부었을 때의 색(투명한 소주 · 귤빛 술 · 커피술 · 뽀얀 막걸리) */
const BASE_COLOR: Record<string, DrinkColor> = {
  "jeju-030": "clear",
  "jeju-007": "citrus",
  "jeju-008": "citrus",
  "jeju-002": "citrus",
  "jeju-012": "coffee",
  "jeju-009": "milk",
};

const MIXER_COLOR: Record<Mixer, DrinkColor> = { tonic: "clear", soda: "clear", juice: "citrus", milk: "milk" };

export type MixPick = { soolId: string | null; mixer: Mixer | null; finish: Finish | null };

export const EMPTY_PICK: MixPick = { soolId: null, mixer: null, finish: null };

/**
 * 잔 모습: 위 액체 색 · 아래로 가라앉은 층 색 · 잔 위 장식 · 채운 높이(0~1).
 * 아무것도 안 골랐으면 빈 잔(liquid null, level 0). 술만 부으면 반쯤, 섞을 것까지 부으면 거의 가득.
 */
export type GlassLook = { liquid: DrinkColor | null; bottom: DrinkColor | null; garnish: Finish | null; level: number };

export function glassLook(pick: MixPick): GlassLook {
  const base = pick.soolId ? (BASE_COLOR[pick.soolId] ?? "clear") : null;
  let liquid: DrinkColor | null = base;
  let bottom: DrinkColor | null = null;
  if (pick.mixer && base) {
    const mixer = MIXER_COLOR[pick.mixer];
    // 투명한 탄산을 부으면 술 색이 옅게 남고, 색 있는 것을 부으면 그 색이 됩니다.
    liquid = mixer === "clear" ? base : mixer;
    // 진한 술(커피술) 위에 우유를 부으면 두 층으로 나뉩니다(몬순 커피 밀크).
    if (base === "coffee" && mixer !== "clear") bottom = "coffee";
  }
  // 석류 시럽은 무거워 아래로 가라앉아 노을빛 층이 됩니다(귀감 선라이즈).
  if (pick.finish === "grenadine" && liquid) bottom = "sunset";
  const level = liquid === null ? 0 : pick.mixer ? 0.8 : 0.4;
  return { liquid, bottom, garnish: pick.finish, level };
}

export function isComplete(pick: MixPick): pick is { soolId: string; mixer: Mixer; finish: Finish } {
  return pick.soolId !== null && pick.mixer !== null && pick.finish !== null;
}

/** 결과: 맞는 레시피면 match, 없는 조합이면 고른 술에 가장 가까운 레시피(near). 다 안 골랐으면 null. */
export type MixResult = { kind: "match" | "near"; cocktail: Cocktail } | null;

export function mixResult(pick: MixPick, cocktails: Cocktail[]): MixResult {
  if (!isComplete(pick) || cocktails.length === 0) return null;
  // 같은 술 3점 · 같은 섞을 것 1점 · 같은 마무리 1점. 술이 가장 중요해서 고른 술의 레시피가 늘 이깁니다.
  const score = (c: Cocktail) => {
    const mix = RECIPE_MIX[c.soolId];
    if (!mix) return -1;
    return (c.soolId === pick.soolId ? 3 : 0) + (mix.mixer === pick.mixer ? 1 : 0) + (mix.finish === pick.finish ? 1 : 0);
  };
  let best = cocktails[0];
  for (const c of cocktails) if (score(c) > score(best)) best = c;
  return { kind: score(best) === 5 ? "match" : "near", cocktail: best };
}
