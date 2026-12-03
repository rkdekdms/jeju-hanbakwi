"use client";
// 내 칵테일 노트 목록. 즐겨찾기(useFavorites)처럼 이 브라우저(localStorage)에만 저장합니다(로그인이 없어서).
// 계산(검사 · 고치기 · 지우기)은 lib/cocktailNotes.ts 의 순수 함수가 하고, 여기는 읽고 쓰기만 합니다.
import { useCallback, useSyncExternalStore } from "react";
import { NOTES_KEY, parseNotes, removeNote, saveNote, type CocktailNote, type NoteDraft, type NoteError } from "@/lib/cocktailNotes";

const EMPTY: CocktailNote[] = [];
const listeners = new Set<() => void>();
let cache: { raw: string | null; notes: CocktailNote[] } | null = null;

function readRaw(): string | null {
  try {
    return window.localStorage.getItem(NOTES_KEY);
  } catch {
    return null; // 사생활 보호 모드 등으로 저장소를 못 쓰면 빈 노트
  }
}

// 같은 글이면 같은 배열을 돌려줘야 React 가 쓸데없이 다시 그리지 않습니다.
function getSnapshot(): CocktailNote[] {
  const raw = readRaw();
  if (cache?.raw !== raw) cache = { raw, notes: parseNotes(raw) };
  return cache.notes;
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  window.addEventListener("storage", listener); // 다른 탭에서 바꾼 것도 따라감
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", listener);
  };
}

function write(notes: CocktailNote[]): boolean {
  try {
    window.localStorage.setItem(NOTES_KEY, JSON.stringify(notes));
    return true;
  } catch {
    return false; // 저장소가 꽉 찼거나 막혀 있음
  } finally {
    listeners.forEach((l) => l());
  }
}

export function useCocktailNotes() {
  const notes = useSyncExternalStore(subscribe, getSnapshot, () => EMPTY);

  /** 저장하고 실패 이유를 돌려줍니다(null = 저장됨, "storage" = 브라우저가 저장을 막음). */
  const save = useCallback((draft: NoteDraft, id?: string): NoteError | "storage" | null => {
    const result = saveNote(getSnapshot(), draft, { id, now: new Date().toISOString(), newId: crypto.randomUUID() });
    if ("error" in result) return result.error;
    return write(result.notes) ? null : "storage";
  }, []);

  const remove = useCallback((id: string) => {
    write(removeNote(getSnapshot(), id));
  }, []);

  return { notes, save, remove };
}
