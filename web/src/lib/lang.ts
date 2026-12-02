// 화면 언어(한국어 · 영어)를 고르는 순수 함수 모음. 상태(저장 · 구독)는 hooks/useLang.ts 가 맡습니다.
// 서버는 술의 이름 · 소개만 영어로 바꿔 주고(docs/api.md "술 주소의 언어"), 주종 · 도시 · 추천 이유는 한국어로 줍니다.
// 그래서 주종 · 도시 이름과 추천 이유 대신 쓸 말은 화면이 여기서 정합니다.
import { TAMRA, TAMRA_EN } from "./brand";
import { cityOf, groupOf, pickNote, type SoolGroup, type SoolPick, type SoolTastePick } from "./sool";

export const LANGS = ["ko", "en"] as const;
export type Lang = (typeof LANGS)[number];
export type Text = typeof TAMRA;

/** 브라우저(localStorage)에 고른 언어를 저장하는 이름 */
export const LANG_KEY = "tamra-lang";

/** 저장된 글을 언어로 바꿉니다. 모르는 값 · 빈 값은 기본(한국어) — 저장소가 망가져도 화면은 뜹니다. */
export function parseLang(raw: string | null | undefined): Lang {
  return raw === "en" ? "en" : "ko";
}

/** 언어에 맞는 문구 묶음 */
export function textFor(lang: Lang): Text {
  return lang === "en" ? TAMRA_EN : TAMRA;
}

/** 갈래 칩 이름. 거를 때는 한국어 값(group)을 그대로 쓰고, 보여 주는 이름만 바꿉니다. */
export function groupLabel(group: SoolGroup, lang: Lang): string {
  return textFor(lang).groupNames[group];
}

/** 카드 위 주종 글. 영어일 때는 원본 주종("탁주(고도)") 대신 갈래 이름을 보여 줍니다(서버가 주종을 번역하지 않아서). */
export function kindLabel(kind: string, lang: Lang): string {
  if (lang === "ko") return kind;
  const group = groupOf(kind);
  return group ? groupLabel(group, lang) : kind;
}

/** 주소에서 찾은 도시 이름(제주시 · 서귀포시). 못 찾으면 "" */
export function cityLabel(address: string, lang: Lang): string {
  const city = cityOf(address);
  return city ? textFor(lang).cityNames[city] : "";
}

/** 음식 추천 카드의 이유 글. 서버 이유는 한국어뿐이라, 영어일 때는 누가 · 어떻게 골랐는지만 짧게 적습니다. */
export function pairingNoteFor(pick: SoolPick, lang: Lang): string {
  return lang === "ko" ? pickNote(pick) : TAMRA_EN.pickBy(pick.by, pick.score);
}

/** 취향 추천 카드의 이유 글. 영어일 때는 한국어 이유 대신 같은 뜻의 한 줄을 씁니다. */
export function tasteNoteFor(pick: SoolTastePick, lang: Lang): string {
  return lang === "ko" ? pick.reasons.join(" · ") : TAMRA_EN.tasteMatch;
}
