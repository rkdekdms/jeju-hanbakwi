"use client";
// 내 별점 표. 즐겨찾기(useFavorites)처럼 이 브라우저(localStorage)에만 저장합니다(로그인이 없어서).
// 카드 여러 장과 지도 화면의 칩이 같은 값을 보도록, 저장소 하나를 useSyncExternalStore 로 함께 구독합니다.
import { useCallback, useSyncExternalStore } from "react";
import { RATINGS_KEY, parseRatings, rate, type Ratings } from "@/lib/ratings";

const EMPTY: Ratings = {};
const listeners = new Set<() => void>();
let cache: { raw: string | null; ratings: Ratings } | null = null;

function readRaw(): string | null {
  try {
    return window.localStorage.getItem(RATINGS_KEY);
  } catch {
    return null; // 사생활 보호 모드 등으로 저장소를 못 쓰면 빈 별점
  }
}

// 같은 글이면 같은 객체를 돌려줘야 React 가 쓸데없이 다시 그리지 않습니다.
function getSnapshot(): Ratings {
  const raw = readRaw();
  if (cache?.raw !== raw) cache = { raw, ratings: parseRatings(raw) };
  return cache.ratings;
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  window.addEventListener("storage", listener); // 다른 탭에서 바꾼 것도 따라감
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", listener);
  };
}

export function useRatings() {
  const ratings = useSyncExternalStore(subscribe, getSnapshot, () => EMPTY);

  const setRating = useCallback((id: string, stars: number) => {
    try {
      window.localStorage.setItem(RATINGS_KEY, JSON.stringify(rate(getSnapshot(), id, stars)));
    } catch {
      // 저장하지 못해도 화면이 죽지는 않습니다.
    }
    listeners.forEach((l) => l());
  }, []);

  return { ratings, of: (id: string) => ratings[id] ?? 0, setRating };
}
