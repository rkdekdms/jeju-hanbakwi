"use client";
// 추천의 "아무거나" 방법(술병 뽑기): 카드 속 술 이름이 빠르게 넘어가다 천천히 멈추고, 뽑힌 술을 카드로 보여 줍니다.
// 계산(어떤 순서로 넘어가고 어디서 멈추나)은 lib/roulette.ts, 술 목록은 useSools(지도와 같은 목록)가 맡습니다.
import { useEffect, useRef, useState } from "react";
import { useSools } from "@/hooks/useSools";
import { useText } from "@/hooks/useLang";
import { spinDelay, spinFrames } from "@/lib/roulette";
import { kindLabel } from "@/lib/lang";
import { useLang } from "@/hooks/useLang";
import type { Sool } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip, notice } from "./ui";

export function RoulettePicker() {
  const t = useText();
  const lang = useLang();
  const { state, reload } = useSools();
  const [spinning, setSpinning] = useState(false);
  const [shown, setShown] = useState<Sool | null>(null); // 카드에 보이는 술
  const [result, setResult] = useState<Sool | null>(null); // 멈춘 술
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  // 화면을 떠나면 돌고 있던 타이머를 끊습니다.
  useEffect(
    () => () => {
      if (timer.current) clearTimeout(timer.current);
    },
    [],
  );

  const items = state.status === "ready" ? state.data.items : [];

  function spin() {
    if (spinning || items.length === 0) return;
    const frames = spinFrames(items.length);
    setSpinning(true);
    setResult(null);
    const step = (i: number) => {
      setShown(items[frames[i]]);
      if (i === frames.length - 1) {
        setSpinning(false);
        setResult(items[frames[i]]);
        return;
      }
      timer.current = setTimeout(() => step(i + 1), spinDelay(i));
    };
    step(0);
  }

  const done = result !== null;

  return (
    <section aria-labelledby="roulette-title" className="space-y-8">
      <h2 id="roulette-title" className="sr-only">
        {t.recommendByRoulette}
      </h2>
      <p className="text-ash">{t.rouletteLead}</p>

      {state.status === "loading" && (
        <p className={notice} role="status">
          {t.rouletteLoading}
        </p>
      )}
      {state.status === "error" && (
        <div className={`${notice} space-y-4`} role="alert">
          <p>{state.message}</p>
          <button type="button" className={nightChip(false)} onClick={reload}>
            {t.soolRetry}
          </button>
        </div>
      )}
      {state.status === "ready" && items.length === 0 && <p className={notice}>{t.rouletteEmpty}</p>}

      {items.length > 0 && (
        <div className="flex flex-col items-center gap-6">
          {/* 카드 더미: 뒤에 비스듬한 카드 두 장을 깔아 "뽑는" 느낌을 냅니다. 멈추면 감귤빛으로 채워집니다. */}
          <div className="relative w-full max-w-sm pb-3 pt-2">
            <div aria-hidden="true" className="absolute inset-x-6 bottom-0 top-4 -rotate-3 rounded-soft border border-night-line bg-night-raised" />
            <div aria-hidden="true" className="absolute inset-x-3 bottom-1 top-3 rotate-2 rounded-soft border border-night-line bg-night-card" />
            <div
              aria-live="polite"
              className={`relative flex min-h-44 flex-col items-center justify-center gap-2 rounded-soft border px-6 py-8 text-center transition-colors ${
                done ? "border-amber bg-night-card shadow-[0_0_32px_rgba(217,138,78,0.35)]" : "border-night-line bg-night-card"
              }`}
            >
              <span aria-hidden="true" className={`text-5xl ${done ? "" : spinning ? "animate-pulse" : "opacity-60"}`}>
                🍶
              </span>
              <p className={`font-title text-2xl font-bold md:text-3xl ${done ? "text-amber" : "text-ivory"}`}>
                {shown ? shown.name : "?"}
              </p>
              <p className="min-h-5 text-sm text-ash">{shown ? kindLabel(shown.kind, lang) : ""}</p>
            </div>
          </div>
          <button
            type="button"
            onClick={spin}
            disabled={spinning}
            className="min-h-12 rounded-pill bg-amber px-10 font-semibold text-night disabled:opacity-40"
          >
            {spinning ? t.rouletteSpinning : done ? t.rouletteAgain : t.rouletteSpin}
          </button>
        </div>
      )}

      {result && (
        <div className="mx-auto max-w-xl">
          <SoolCard sool={result} all={items} />
        </div>
      )}
    </section>
  );
}
