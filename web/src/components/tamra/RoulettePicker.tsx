"use client";
// 추천의 "아무거나" 방법: 룰렛을 돌리면 술 이름이 빠르게 바뀌다 천천히 멈추고, 멈춘 술을 카드로 보여 줍니다.
// 계산(어떤 순서로 바뀌고 어디서 멈추나)은 lib/roulette.ts, 술 목록은 useSools(지도와 같은 목록)가 맡습니다.
import { useEffect, useRef, useState } from "react";
import { useSools } from "@/hooks/useSools";
import { useText } from "@/hooks/useLang";
import { spinDelay, spinFrames } from "@/lib/roulette";
import type { Sool } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip, notice } from "./ui";

export function RoulettePicker() {
  const t = useText();
  const { state, reload } = useSools();
  const [spinning, setSpinning] = useState(false);
  const [shown, setShown] = useState<Sool | null>(null); // 돌아가는 동안 보이는 이름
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
          {/* 돌아가는 이름 칸. 멈추면 감귤빛 테두리로 "골라졌다"를 알립니다. */}
          <div
            aria-live="polite"
            className={`flex min-h-28 w-full max-w-xl items-center justify-center rounded-soft border px-6 py-6 text-center font-title text-2xl font-bold md:text-3xl ${
              result ? "border-amber bg-amber/15 text-amber" : "border-night-line text-ivory"
            }`}
          >
            {shown ? shown.name : "?"}
          </div>
          <button
            type="button"
            onClick={spin}
            disabled={spinning}
            className="min-h-12 rounded-pill bg-amber px-8 font-semibold text-night disabled:opacity-40"
          >
            {spinning ? t.rouletteSpinning : result ? t.rouletteAgain : t.rouletteSpin}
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
