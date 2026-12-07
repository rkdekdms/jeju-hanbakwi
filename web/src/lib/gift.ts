// 선물 고르기 입력(받는 사람 · 예산 · 취향)을 서버에 보낼 한 줄로 합치는 순수 함수. 서버 규칙은 docs/api.md "GET /sools/gift".

/** 서버가 받는 글 길이(docs/api.md). 넘으면 422 라 화면에서 먼저 자릅니다. */
export const MAX_WISH_LENGTH = 80;

export type GiftForm = { who: string; budget: string; taste: string };

const squash = (text: string) => text.trim().replace(/\s+/g, " ");

/**
 * 세 칸을 "부모님 환갑, 예산 5만 원대, 순한 걸로" 한 줄로 합칩니다. 빈 칸은 빼고, 80자까지.
 * 받는 사람(who)이 비었으면 "" — 화면은 이때 찾기를 하지 않습니다.
 */
export function composeWish(form: GiftForm): string {
  const who = squash(form.who);
  if (!who) return "";
  const budget = squash(form.budget);
  const taste = squash(form.taste);
  return [who, budget && `예산 ${budget}`, taste].filter(Boolean).join(", ").slice(0, MAX_WISH_LENGTH).trim();
}

/** 이미 합쳐진 글(composeWish 결과)을 서버에 보낼 모양으로. usePairing 의 normalize 로 씁니다. */
export const normalizeWish = (input: string) => squash(input).slice(0, MAX_WISH_LENGTH).trim();
