"use client";
// 나이 확인 상태. 답을 브라우저에 저장하지 않으므로, 사이트에 들어올 때(새로 열거나 새로고침할 때)마다 다시 묻습니다.
// 사이트 안에서 화면을 옮겨 다닐 때는 틀(layout)이 그대로 남아 있어 다시 묻지 않습니다.
import { useCallback, useState } from "react";

export type AgeGateStatus = "ask" | "declined" | "ok";

export function useAgeGate() {
  const [status, setStatus] = useState<AgeGateStatus>("ask");

  const confirm = useCallback(() => setStatus("ok"), []);
  const decline = useCallback(() => setStatus("declined"), []);
  const retry = useCallback(() => setStatus("ask"), []);

  return { status, confirm, decline, retry };
}
