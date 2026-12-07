"use client";
// 음식으로 술 찾기: 찾기를 누르면 서버(GET /sools/pairing)에 묻고, 아직 안 찾음 · 찾는 중 · 오류 · 결과 상태를 돌려줍니다.
// 화면(PairingSearch)은 이 훅만 쓰고 fetch 는 모릅니다.
// "무엇을 어떤 언어로 찾나"를 상태로 두고 불러오기는 effect 가 맡아서, 언어를 바꾸면 같은 음식을 그 언어로 다시 찾습니다.
import { useCallback, useEffect, useState } from "react";
import { errorMessage, getPairing } from "@/lib/api";
import type { AiAuth } from "@/lib/api";
import type { Lang } from "@/lib/lang";
import { normalizeFood, type SoolPairing } from "@/lib/sool";
import { readAiKey, readDeviceId } from "./useAiKey";
import { useLang } from "./useLang";

type State =
  | { status: "idle" }
  | { status: "loading"; food: string }
  | { status: "error"; food: string; message: string }
  | { status: "ready"; data: SoolPairing };

type Result = { key: string; data: SoolPairing } | { key: string; error: unknown };

type Fetcher = (text: string, lang: Lang, auth: AiAuth) => Promise<SoolPairing>;

/** fetcher: 서버에 묻는 함수. 음식(getPairing)이 기본이고, 선물 고르기는 getGift 를 넣어 같은 상태 흐름을 씁니다. */
export function usePairing(fetcher: Fetcher = getPairing, normalize: (input: string) => string = normalizeFood) {
  const lang = useLang();
  const [query, setQuery] = useState<{ food: string; attempt: number } | null>(null);
  const [result, setResult] = useState<Result | null>(null);
  const key = query ? `${lang}-${query.attempt}` : "";

  useEffect(() => {
    if (!query) return;
    // 빨리 두 번 찾거나 언어를 바꾸면 앞의 응답이 늦게 올 수 있어, 마지막 것만 화면에 반영합니다.
    let alive = true;
    const k = `${lang}-${query.attempt}`;
    // 기기 번호 · 내 키는 찾을 때마다 저장소에서 읽습니다(키를 넣으면 다음 찾기부터 그 키로).
    fetcher(query.food, lang, { deviceId: readDeviceId(), apiKey: readAiKey() })
      .then((data) => alive && setResult({ key: k, data }))
      .catch((error) => alive && setResult({ key: k, error }));
    return () => {
      alive = false;
    };
  }, [query, lang, fetcher]);

  const search = useCallback((input: string) => {
    const food = normalize(input);
    if (!food) return;
    // 같은 음식을 다시 찾아도(다시 시도) 새로 묻도록 번호를 올립니다.
    setQuery((prev) => ({ food, attempt: (prev?.attempt ?? 0) + 1 }));
  }, [normalize]);

  let state: State;
  if (!query) state = { status: "idle" };
  else if (!result || result.key !== key) state = { status: "loading", food: query.food };
  else if ("data" in result) state = { status: "ready", data: result.data };
  else state = { status: "error", food: query.food, message: errorMessage(result.error, lang) };
  return { state, search };
}
