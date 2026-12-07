// 관리자 찾기 목록의 커서 기반 쪽 나누기(docs/api.md "쪽 나누기(커서)"). 상태는 hooks/useCursorList.ts 가 들고, 여기는 순수 함수만.

/** 서버가 한 번에 주는 모양. next_cursor 는 뜻을 몰라도 되는 글이고, 마지막 쪽이면 null */
export type CursorPage<T> = { items: T[]; total: number; next_cursor: string | null };

/** 한 번에 받을 수(서버 기본과 같음) · 서버가 받는 가장 큰 수 */
export const PAGE_SIZE = 20;
export const PAGE_MAX = 100;

/** 다음 쪽을 뒤에 붙입니다. 이미 있는 줄(같은 열쇠)은 다시 넣지 않습니다. */
export function appendPage<T>(prev: T[], next: T[], keyOf: (item: T) => string): T[] {
  const seen = new Set(prev.map(keyOf));
  return [...prev, ...next.filter((item) => !seen.has(keyOf(item)))];
}

/** 저장 · 숨기기 뒤 다시 불러올 때 몇 개를 받을지: 보고 있던 만큼(20~100). 그래야 "더 보기"로 연 줄이 닫히지 않습니다. */
export function reloadLimit(loaded: number): number {
  return Math.min(PAGE_MAX, Math.max(PAGE_SIZE, loaded));
}
