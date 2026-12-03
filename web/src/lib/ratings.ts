// 내 별점 계산(순수 함수). 저장은 hooks/useRatings.ts 가 브라우저(localStorage)에 합니다.
// 모든 사람의 평균이 아니라 각자 기록용입니다. 로그인이 없어 한 사람이 여러 번 매길 수 있고,
// 쓰는 사람이 적으면 평균이 믿기 어려워서입니다(사용자와 정함). 앱(ratings.dart)과 같은 규칙입니다.
import type { Sool } from "./sool";

export const RATINGS_KEY = "tamra-sool-ratings";

/** 술 id → 내 별점(1~5). 안 매긴 술은 없습니다. */
export type Ratings = Readonly<Record<string, number>>;

const valid = (n: unknown): n is number => typeof n === "number" && Number.isInteger(n) && n >= 1 && n <= 5;

/** 저장된 글을 별점 표로. 비었거나 깨진 값 · 1~5 가 아닌 값은 버립니다(사이트는 계속 동작). */
export function parseRatings(raw: string | null): Ratings {
  if (!raw) return {};
  try {
    const value: unknown = JSON.parse(raw);
    if (typeof value !== "object" || value === null || Array.isArray(value)) return {};
    return Object.fromEntries(Object.entries(value).filter(([, n]) => valid(n)));
  } catch {
    return {};
  }
}

/** 별점을 매긴 새 표. 같은 별을 다시 누르면(또는 0) 별점을 지웁니다. */
export function rate(ratings: Ratings, id: string, stars: number): Ratings {
  const next = { ...ratings };
  if (stars === ratings[id] || !valid(stars)) delete next[id];
  else next[id] = stars;
  return next;
}

/** 별점을 매긴 술만, 내 별점 높은 순으로(같은 별점은 원래 목록 순서). */
export function sortByMyRating(sools: Sool[], ratings: Ratings): Sool[] {
  return sools.filter((s) => ratings[s.id]).sort((a, b) => ratings[b.id] - ratings[a.id]);
}
