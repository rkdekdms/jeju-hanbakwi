"use client";
// 나이 확인 상태를 브라우저 저장소(localStorage)에서 읽고 씁니다.
// - 서버에서 그릴 때는 저장소가 없으므로 "checking"(덮개만)으로 그리고, 브라우저에서 바로 실제 값으로 바꿉니다.
// - 저장소를 막아 둔 브라우저(사생활 보호 모드 등)에서도 화면이 죽지 않게 모든 읽기·쓰기를 try 로 감쌉니다.
import { useCallback, useState, useSyncExternalStore } from "react";
import { AGE_GATE_KEY, isAgeConfirmed } from "@/lib/ageGate";

export type AgeGateStatus = "checking" | "ask" | "declined" | "ok";

// 같은 탭에서 값을 바꿨을 때도 다시 읽도록 알리는 이벤트 이름
const CHANGE_EVENT = "tamra-age-gate-change";

function readStored(): string | null {
  try {
    return window.localStorage.getItem(AGE_GATE_KEY);
  } catch {
    return null;
  }
}

function subscribe(onChange: () => void) {
  window.addEventListener("storage", onChange);
  window.addEventListener(CHANGE_EVENT, onChange);
  return () => {
    window.removeEventListener("storage", onChange);
    window.removeEventListener(CHANGE_EVENT, onChange);
  };
}

const getSnapshot = () => isAgeConfirmed(readStored(), Date.now());
const getServerSnapshot = () => null; // null = 아직 모름(서버)

export function useAgeGate() {
  const confirmed = useSyncExternalStore(subscribe, getSnapshot, getServerSnapshot);
  // "아니요"는 저장하지 않습니다. 새로고침하면 다시 묻습니다.
  const [declined, setDeclined] = useState(false);
  // 저장소가 막혀 있어도 "예"를 누른 이 화면에서는 통과시키기 위한 값
  const [confirmedHere, setConfirmedHere] = useState(false);

  const confirm = useCallback(() => {
    try {
      window.localStorage.setItem(AGE_GATE_KEY, String(Date.now()));
    } catch {
      // 저장하지 못해도 지금 화면은 통과시킵니다(다음에 다시 물을 뿐).
    }
    setConfirmedHere(true);
    window.dispatchEvent(new Event(CHANGE_EVENT));
  }, []);

  const decline = useCallback(() => setDeclined(true), []);
  const retry = useCallback(() => setDeclined(false), []);

  let status: AgeGateStatus;
  if (confirmed === null) status = "checking";
  else if (confirmed || confirmedHere) status = "ok";
  else if (declined) status = "declined";
  else status = "ask";

  return { status, confirm, decline, retry };
}
