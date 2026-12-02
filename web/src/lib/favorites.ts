// 즐겨찾기 계산(순수 함수). 저장은 hooks/useFavorites.ts 가 브라우저(localStorage)에 합니다.
// 로그인이 없는 사이트라 서버가 아니라 이 브라우저에만 둡니다. 앱(favorites_controller.dart)과 같은 규칙입니다.
import type { Sool } from "./sool";

export const FAVORITES_KEY = "tamra-favorite-sools";

/** 저장된 글을 id 목록으로. 비었거나 깨진 값이면 빈 목록(사이트는 계속 동작). */
export function parseFavorites(raw: string | null): string[] {
  if (!raw) return [];
  try {
    const value: unknown = JSON.parse(raw);
    return Array.isArray(value) ? [...new Set(value.filter((v): v is string => typeof v === "string"))] : [];
  } catch {
    return [];
  }
}

/** 있으면 빼고 없으면 넣은 새 목록(원래 목록은 바꾸지 않음). */
export function toggleFavorite(ids: readonly string[], id: string): string[] {
  return ids.includes(id) ? ids.filter((x) => x !== id) : [...ids, id];
}

/** 즐겨찾기한 술만 남깁니다(목록 순서는 그대로). */
export function filterByIds(sools: Sool[], ids: readonly string[]): Sool[] {
  return sools.filter((s) => ids.includes(s.id));
}
