"use client";
// 화면 언어(ko · en). 머리글 · 나이 확인 창 · 카드가 모두 같은 값을 보도록, 저장소 하나를 useSyncExternalStore 로 구독합니다.
// (useFavorites 와 같은 방식이라 Provider 로 감쌀 필요가 없고, 서버에서 그릴 때는 늘 한국어라 첫 화면이 어긋나지 않습니다.)
// 고른 언어는 이 브라우저(localStorage)에 저장하지만, 저장소를 못 써도 이번 방문 동안은 바뀐 언어로 보입니다.
import { useSyncExternalStore } from "react";
import { LANG_KEY, parseLang, textFor, type Lang } from "@/lib/lang";

const listeners = new Set<() => void>();
let current: Lang | null = null; // 처음 읽을 때 저장소에서 가져옵니다

function readStored(): Lang {
  try {
    return parseLang(window.localStorage.getItem(LANG_KEY));
  } catch {
    return "ko"; // 사생활 보호 모드 등으로 저장소를 못 쓰면 기본 한국어
  }
}

function getSnapshot(): Lang {
  if (current === null) current = readStored();
  return current;
}

function subscribe(listener: () => void) {
  // 다른 탭에서 언어를 바꾸면 이 탭도 따라갑니다.
  const onStorage = (e: StorageEvent) => {
    if (e.key !== LANG_KEY) return;
    current = parseLang(e.newValue);
    listener();
  };
  listeners.add(listener);
  window.addEventListener("storage", onStorage);
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", onStorage);
  };
}

/** 언어를 바꿉니다. 저장하지 못해도 화면은 바뀝니다. */
export function setLang(lang: Lang) {
  current = lang;
  try {
    window.localStorage.setItem(LANG_KEY, lang);
  } catch {
    // 저장 실패는 무시합니다(다시 열면 한국어로 돌아갈 뿐).
  }
  listeners.forEach((l) => l());
}

/** 지금 언어 */
export function useLang(): Lang {
  return useSyncExternalStore(subscribe, getSnapshot, () => "ko" as const);
}

/** 지금 언어의 문구 묶음(TAMRA / TAMRA_EN) */
export function useText() {
  return textFor(useLang());
}
