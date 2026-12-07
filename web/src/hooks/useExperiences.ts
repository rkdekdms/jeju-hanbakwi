"use client";
// 경험하기 자료(체험하는 곳 목록 · 한 곳)를 서버에서 불러오고, 불러오는 중 · 오류 상태를 함께 돌려줍니다.
// 화면(VisitExperiences · VisitPlaceDetail)은 이 훅만 쓰고 fetch 는 모릅니다. useSools 와 같은 차례입니다.
// 언어를 바꾸면 그 언어로 다시 불러오고, 새 자료가 올 때까지 앞 자료를 그대로 보여 줍니다.
import { useCallback, useEffect, useState } from "react";
import { ApiError, errorMessage, getExperience, getExperiences } from "@/lib/api";
import type { Lang } from "@/lib/lang";
import type { ExperienceList, ExperiencePlace } from "@/lib/experiences";
import { useLang } from "./useLang";

export type LoadState<T> =
  | { status: "loading" }
  | { status: "missing" } // 서버가 404(없거나 숨긴 곳)
  | { status: "error"; message: string }
  | { status: "ready"; data: T };

type Result<T> = { id: string; key: string; data: T } | { id: string; key: string; error: unknown };

function useLoad<T>(load: (lang: Lang) => Promise<T>, id: string): { state: LoadState<T>; reload: () => void } {
  const lang = useLang();
  const [attempt, setAttempt] = useState(0);
  const [result, setResult] = useState<Result<T> | null>(null);
  const key = `${id}-${lang}-${attempt}`;

  useEffect(() => {
    let alive = true; // 화면을 떠났거나 언어를 또 바꾼 뒤 늦게 온 응답은 버립니다.
    load(lang)
      .then((data) => alive && setResult({ id, key, data }))
      .catch((error) => alive && setResult({ id, key, error }));
    return () => {
      alive = false;
    };
    // load 는 id 로 바뀝니다(부르는 쪽이 id 마다 새 함수를 만들기 때문에 key 로만 다시 불러옵니다).
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key]);

  const reload = useCallback(() => setAttempt((n) => n + 1), []);

  let state: LoadState<T>;
  if (result && "data" in result && result.id === id) state = { status: "ready", data: result.data };
  else if (result && "error" in result && result.key === key)
    state =
      result.error instanceof ApiError && result.error.status === 404
        ? { status: "missing" }
        : { status: "error", message: errorMessage(result.error, lang) };
  else state = { status: "loading" };
  return { state, reload };
}

/** 체험하는 곳 전부 (GET /experiences) */
export function useExperiences() {
  return useLoad<ExperienceList>(getExperiences, "list");
}

/** 곳 하나 (GET /experiences/{slug}) */
export function useExperience(slug: string) {
  return useLoad<ExperiencePlace>((lang) => getExperience(slug, lang), slug);
}
