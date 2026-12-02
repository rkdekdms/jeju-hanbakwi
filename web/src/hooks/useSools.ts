"use client";
// 제주의 술 목록을 서버에서 불러오고, 불러오는 중 · 오류 상태를 함께 돌려줍니다.
// 화면(SoolExplorer)은 이 훅만 쓰고 fetch 는 모릅니다. 다시 시도하면 reload 를 부릅니다.
// 언어를 바꾸면 그 언어로 다시 불러옵니다. 이때 새 목록이 올 때까지 앞 목록을 그대로 보여 줘서,
// 지도 · 고른 갈래가 사라졌다 다시 생기지 않게 합니다.
import { useCallback, useEffect, useState } from "react";
import { errorMessage, getSools } from "@/lib/api";
import type { SoolList } from "@/lib/sool";
import { useLang } from "./useLang";

type State =
  | { status: "loading" }
  | { status: "error"; message: string }
  | { status: "ready"; data: SoolList };

// 받은 결과. 오류는 글이 아닌 그대로 두어, 언어를 바꾸면 오류 글도 바뀌게 합니다.
type Result = { key: string; data: SoolList } | { key: string; error: unknown };

export function useSools(): { state: State; reload: () => void } {
  const lang = useLang();
  const [attempt, setAttempt] = useState(0);
  const [result, setResult] = useState<Result | null>(null);
  const key = `${lang}-${attempt}`;

  useEffect(() => {
    let alive = true; // 화면을 떠났거나 언어를 또 바꾼 뒤 늦게 온 응답은 버립니다.
    const k = `${lang}-${attempt}`;
    getSools(lang)
      .then((data) => alive && setResult({ key: k, data }))
      .catch((error) => alive && setResult({ key: k, error }));
    return () => {
      alive = false;
    };
  }, [lang, attempt]);

  const reload = useCallback(() => setAttempt((n) => n + 1), []);

  let state: State;
  if (result && "data" in result) state = { status: "ready", data: result.data };
  else if (result && result.key === key) state = { status: "error", message: errorMessage(result.error, lang) };
  else state = { status: "loading" };
  return { state, reload };
}
