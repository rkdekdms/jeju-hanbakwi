"use client";
// 취향 추천: 세 질문의 답을 모으고, "추천 받기"를 누르면 서버(GET /sools/taste)에 묻습니다.
// 화면(TasteQuiz)은 이 훅만 쓰고 fetch 는 모릅니다. 상태: 고르는 중 · 찾는 중 · 오류 · 결과.
import { useCallback, useRef, useState } from "react";
import { errorMessage, getTaste } from "@/lib/api";
import { completeAnswers, type SoolTasteResult, type TasteAnswers } from "@/lib/sool";

type Result =
  | { status: "idle" }
  | { status: "loading" }
  | { status: "error"; message: string }
  | { status: "ready"; data: SoolTasteResult };

export function useTaste() {
  const [picked, setPicked] = useState<Partial<TasteAnswers>>({});
  const [result, setResult] = useState<Result>({ status: "idle" });
  const latest = useRef(0); // 빨리 두 번 눌러도 마지막 요청만 반영합니다

  const choose = useCallback(<K extends keyof TasteAnswers>(key: K, value: TasteAnswers[K]) => {
    setPicked((prev) => ({ ...prev, [key]: value }));
  }, []);

  const submit = useCallback(() => {
    const answers = completeAnswers(picked);
    if (!answers) return;
    const ticket = ++latest.current;
    setResult({ status: "loading" });
    getTaste(answers)
      .then((data) => ticket === latest.current && setResult({ status: "ready", data }))
      .catch((error) => ticket === latest.current && setResult({ status: "error", message: errorMessage(error) }));
  }, [picked]);

  const reset = useCallback(() => {
    latest.current++;
    setPicked({});
    setResult({ status: "idle" });
  }, []);

  return { picked, ready: completeAnswers(picked) !== null, result, choose, submit, reset };
}
