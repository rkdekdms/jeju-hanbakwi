"use client";
// 즐겨찾기한 술 id 목록. 이 브라우저(localStorage)에만 저장합니다(로그인이 없어서 서버에 두지 않음).
// 카드 여러 장과 지도 화면의 칩이 같은 값을 보도록, 저장소 하나를 useSyncExternalStore 로 함께 구독합니다.
import { useCallback, useSyncExternalStore } from "react";
import { FAVORITES_KEY, parseFavorites, toggleFavorite } from "@/lib/favorites";

const EMPTY: string[] = [];
const listeners = new Set<() => void>();
let cache: { raw: string | null; ids: string[] } | null = null;

function readRaw(): string | null {
  try {
    return window.localStorage.getItem(FAVORITES_KEY);
  } catch {
    return null; // 사생활 보호 모드 등으로 저장소를 못 쓰면 빈 즐겨찾기
  }
}

// 같은 글이면 같은 배열을 돌려줘야 React 가 쓸데없이 다시 그리지 않습니다.
function getSnapshot(): string[] {
  const raw = readRaw();
  if (cache?.raw !== raw) cache = { raw, ids: parseFavorites(raw) };
  return cache.ids;
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  window.addEventListener("storage", listener); // 다른 탭에서 바꾼 것도 따라감
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", listener);
  };
}

export function useFavorites() {
  // 서버에서 그릴 때는 저장소가 없으므로 빈 목록
  const ids = useSyncExternalStore(subscribe, getSnapshot, () => EMPTY);

  const toggle = useCallback((id: string) => {
    const next = toggleFavorite(getSnapshot(), id);
    try {
      window.localStorage.setItem(FAVORITES_KEY, JSON.stringify(next));
    } catch {
      // 저장하지 못해도 화면이 죽지는 않습니다(다시 열면 사라질 수 있음).
    }
    listeners.forEach((l) => l());
  }, []);

  return { ids, has: (id: string) => ids.includes(id), toggle };
}
