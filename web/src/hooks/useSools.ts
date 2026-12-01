"use client";
// 제주의 술 목록을 서버에서 불러오고, 불러오는 중 · 오류 상태를 함께 돌려줍니다.
// 화면(SoolList)은 이 훅만 쓰고 fetch 는 모릅니다. 다시 시도하면 reload 를 부릅니다.
import { useCallback, useEffect, useState } from "react";
import { errorMessage, getSools } from "@/lib/api";
import type { SoolList } from "@/lib/sool";

type State =
  | { status: "loading" }
  | { status: "error"; message: string }
  | { status: "ready"; data: SoolList };

export function useSools() {
  const [state, setState] = useState<State>({ status: "loading" });
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    let alive = true; // 화면을 떠난 뒤 늦게 온 응답으로 상태를 바꾸지 않게 합니다.
    getSools()
      .then((data) => alive && setState({ status: "ready", data }))
      .catch((error) => alive && setState({ status: "error", message: errorMessage(error) }));
    return () => {
      alive = false;
    };
  }, [attempt]);

  const reload = useCallback(() => {
    setState({ status: "loading" });
    setAttempt((n) => n + 1);
  }, []);

  return { state, reload };
}
