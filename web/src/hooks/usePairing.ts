"use client";
// 음식으로 술 찾기: 찾기를 누르면 서버(GET /sools/pairing)에 묻고, 아직 안 찾음 · 찾는 중 · 오류 · 결과 상태를 돌려줍니다.
// 화면(PairingSearch)은 이 훅만 쓰고 fetch 는 모릅니다.
import { useCallback, useRef, useState } from "react";
import { errorMessage, getPairing } from "@/lib/api";
import { normalizeFood, type SoolPairing } from "@/lib/sool";

type State =
  | { status: "idle" }
  | { status: "loading"; food: string }
  | { status: "error"; food: string; message: string }
  | { status: "ready"; data: SoolPairing };

export function usePairing() {
  const [state, setState] = useState<State>({ status: "idle" });
  // 빨리 두 번 찾으면 앞의 응답이 늦게 올 수 있어, 마지막으로 찾은 것만 화면에 반영합니다.
  const latest = useRef(0);

  const search = useCallback((input: string) => {
    const food = normalizeFood(input);
    if (!food) return;
    const ticket = ++latest.current;
    setState({ status: "loading", food });
    getPairing(food)
      .then((data) => ticket === latest.current && setState({ status: "ready", data }))
      .catch((error) => ticket === latest.current && setState({ status: "error", food, message: errorMessage(error) }));
  }, []);

  return { state, search };
}
