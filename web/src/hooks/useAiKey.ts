"use client";
// 내 Gemini API 키 · 기기 번호를 이 브라우저(localStorage)에만 저장합니다. 서버에는 저장하지 않습니다.
// 키 입력칸(AiKeyPanel)과 추천 불러오기(usePairing)가 같은 값을 보도록 useFavorites 처럼 저장소 하나를 함께 구독합니다.
import { useCallback, useSyncExternalStore } from "react";
import { AI_KEY_KEY, DEVICE_KEY, isApiKeyShape, isDeviceId, makeDeviceId } from "@/lib/aiKey";

const listeners = new Set<() => void>();

/** 저장한 내 키(없으면 null). 저장소를 못 쓰면(사생활 보호 모드 등) null. */
export function readAiKey(): string | null {
  try {
    return window.localStorage.getItem(AI_KEY_KEY);
  } catch {
    return null;
  }
}

/** 이 브라우저의 기기 번호. 처음이면 만들어 저장합니다. 저장하지 못하면 번호 없이(null) 보냅니다 → 서버가 IP 로 셈. */
export function readDeviceId(): string | null {
  try {
    const saved = window.localStorage.getItem(DEVICE_KEY);
    if (isDeviceId(saved)) return saved;
    const id = makeDeviceId();
    window.localStorage.setItem(DEVICE_KEY, id);
    return id;
  } catch {
    return null;
  }
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  window.addEventListener("storage", listener); // 다른 탭에서 바꾼 것도 따라감
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", listener);
  };
}

export function useAiKey() {
  const key = useSyncExternalStore(subscribe, readAiKey, () => null);

  /** 모양이 맞을 때만 저장하고 true. */
  const save = useCallback((input: string) => {
    const value = input.trim();
    if (!isApiKeyShape(value)) return false;
    try {
      window.localStorage.setItem(AI_KEY_KEY, value);
    } catch {
      return false;
    }
    listeners.forEach((l) => l());
    return true;
  }, []);

  const clear = useCallback(() => {
    try {
      window.localStorage.removeItem(AI_KEY_KEY);
    } catch {
      // 지우지 못해도 화면은 그대로 둡니다
    }
    listeners.forEach((l) => l());
  }, []);

  return { key, save, clear };
}
