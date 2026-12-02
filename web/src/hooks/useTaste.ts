"use client";
// 취향 추천: 세 질문의 답을 모으고, "추천 받기"를 누르면 서버(GET /sools/taste)에 묻습니다.
// 화면(TasteQuiz)은 이 훅만 쓰고 fetch 는 모릅니다. 상태: 고르는 중 · 찾는 중 · 오류 · 결과.
// 보낸 답을 상태로 두고 불러오기는 effect 가 맡아서, 언어를 바꾸면 같은 답으로 그 언어의 결과를 다시 받습니다.
import { useCallback, useEffect, useRef, useState } from "react";
import { errorMessage, getTaste } from "@/lib/api";
import { completeAnswers, type SoolTasteResult, type TasteAnswers } from "@/lib/sool";
import { useLang } from "./useLang";

type ResultState =
  | { status: "idle" }
  | { status: "loading" }
  | { status: "error"; message: string }
  | { status: "ready"; data: SoolTasteResult };

type Result = { key: string; data: SoolTasteResult } | { key: string; error: unknown };

export function useTaste() {
  const lang = useLang();
  const [picked, setPicked] = useState<Partial<TasteAnswers>>({});
  const [query, setQuery] = useState<{ answers: TasteAnswers; attempt: number } | null>(null);
  const [response, setResponse] = useState<Result | null>(null);
  const sent = useRef(0);
  const key = query ? `${lang}-${query.attempt}` : "";

  useEffect(() => {
    if (!query) return;
    let alive = true; // 빨리 두 번 눌러도 · 언어를 바꿔도 마지막 요청만 반영합니다
    const k = `${lang}-${query.attempt}`;
    getTaste(query.answers, lang)
      .then((data) => alive && setResponse({ key: k, data }))
      .catch((error) => alive && setResponse({ key: k, error }));
    return () => {
      alive = false;
    };
  }, [query, lang]);

  const choose = useCallback(<K extends keyof TasteAnswers>(key: K, value: TasteAnswers[K]) => {
    setPicked((prev) => ({ ...prev, [key]: value }));
  }, []);

  const submit = useCallback(() => {
    const answers = completeAnswers(picked);
    if (!answers) return;
    // 다시 고르기 뒤에도 번호가 겹치지 않게 계속 올립니다(겹치면 예전 결과를 새 결과로 착각합니다).
    sent.current += 1;
    setQuery({ answers, attempt: sent.current });
  }, [picked]);

  const reset = useCallback(() => {
    setPicked({});
    setQuery(null);
  }, []);

  let result: ResultState;
  if (!query) result = { status: "idle" };
  else if (!response || response.key !== key) result = { status: "loading" };
  else if ("data" in response) result = { status: "ready", data: response.data };
  else result = { status: "error", message: errorMessage(response.error, lang) };

  return { picked, ready: completeAnswers(picked) !== null, result, choose, submit, reset };
}
