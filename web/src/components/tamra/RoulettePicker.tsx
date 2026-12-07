"use client";
// 추천의 "아무거나" 방법(술병 뽑기): 카드 속 술 이름이 빠르게 넘어가다 천천히 멈추고, 뽑힌 술을 카드로 보여 줍니다.
// 계산(어떤 순서로 넘어가고 어디서 멈추나)은 lib/roulette.ts, 술 목록은 useSools(지도와 같은 목록)가 맡습니다.
import { useEffect, useRef, useState } from "react";
import { useSools } from "@/hooks/useSools";
import { useText } from "@/hooks/useLang";
import { spinDelay, spinFrames } from "@/lib/roulette";
import type { Sool } from "@/lib/sool";
import { RouletteResult } from "./RouletteResult";
import { nightChip, notice } from "./ui";

export function RoulettePicker() {
  const t = useText();
  const { state, reload } = useSools();
  const [spinning, setSpinning] = useState(false);
  const [frames, setFrames] = useState<number[]>([]); // 슬롯에서 지나갈 술 번호 순서
  const [step, setStep] = useState(-1); // 지금 몇 번째 칸인지(-1 = 아직 안 돌림)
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
    const order = spinFrames(items.length);
    setFrames(order);
    setSpinning(true);
    setResult(null);
    const go = (i: number) => {
      setStep(i);
      if (i === order.length - 1) {
        setSpinning(false);
        setResult(items[order[i]]);
        return;
      }
      timer.current = setTimeout(() => go(i + 1), spinDelay(i));
    };
    go(0);
  }

  const done = result !== null;
  // 슬롯 창에 보이는 세 줄: 앞 · 지금 · 다음. 가장자리에서는 목록에서 이웃한 술로 채웁니다.
  const n = items.length;
  const cur = step >= 0 ? frames[step] : -1;
  const prevName = cur >= 0 ? items[step > 0 ? frames[step - 1] : (cur + n - 1) % n].name : "";
  const nextName = cur >= 0 ? items[step < frames.length - 1 ? frames[step + 1] : (cur + 1) % n].name : "";

  return (
    <section aria-labelledby="roulette-title" className="space-y-8">
      <h2 id="roulette-title" className="sr-only">
        {t.recommendByRoulette}
      </h2>
      <p className="break-keep text-xs tracking-tighter text-ash sm:text-base sm:tracking-normal">{t.rouletteLead}</p>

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
      {state.status === "ready" && n === 0 && <p className={notice}>{t.rouletteEmpty}</p>}

      {n > 0 && (
        <div className="flex flex-col items-center gap-6">
          {/* 슬롯 창: 가운데 줄이 "뽑힌 줄". 위아래 줄은 흐리게 보여 이름이 넘어가는 느낌을 냅니다. */}
          <div aria-live="polite" className="relative h-48 w-full max-w-sm overflow-hidden rounded-soft border border-night-line bg-night-card">
            <div key={step} className={`absolute inset-x-0 top-0 ${spinning ? "reel-up" : ""}`} style={{ marginTop: "-4rem" }}>
              <p className="flex h-16 items-center justify-center px-4 text-lg text-ash/50">{prevName}</p>
              <p className="flex h-16 items-center justify-center px-4 text-lg text-ash/50">{prevName}</p>
              <p className={`flex h-16 items-center justify-center px-4 font-title text-2xl font-bold ${done ? "text-amber" : "text-ivory"}`}>
                {cur >= 0 ? items[cur].name : "?"}
              </p>
              <p className="flex h-16 items-center justify-center px-4 text-lg text-ash/50">{nextName}</p>
            </div>
            {/* 가운데 줄 표시 */}
            <div
              aria-hidden="true"
              className={`pointer-events-none absolute inset-x-0 top-16 h-16 border-y ${done ? "border-amber bg-amber/10" : "border-amber/40"}`}
            />
            <div aria-hidden="true" className="pointer-events-none absolute inset-x-0 top-0 h-12 bg-gradient-to-b from-night-card to-transparent" />
            <div aria-hidden="true" className="pointer-events-none absolute inset-x-0 bottom-0 h-12 bg-gradient-to-t from-night-card to-transparent" />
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
        <div className="mx-auto max-w-3xl">
          <RouletteResult sool={result} all={items} />
        </div>
      )}
    </section>
  );
}
