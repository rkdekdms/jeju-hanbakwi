"use client";
// 추천의 "아무거나" 방법: 바퀴를 돌리면 천천히 멈추고, 뽑힌 술을 카드로 보여 줍니다.
// 계산(어느 술 · 몇 도 돌지)은 lib/roulette.ts, 술 목록은 useSools(지도와 같은 목록)가 맡습니다.
import { useEffect, useRef, useState } from "react";
import { useSools } from "@/hooks/useSools";
import { useText } from "@/hooks/useLang";
import { nextAngle, pickIndex, SPIN_MS } from "@/lib/roulette";
import type { Sool } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip, notice } from "./ui";

const SLICES = 10;
const R = 100; // 바퀴 반지름(viewBox 기준)

// 부채꼴 한 조각의 path. 위(12시)에서 시계 방향으로 i 번째 조각.
function slicePath(i: number): string {
  const a0 = ((i * 360) / SLICES - 90) * (Math.PI / 180);
  const a1 = (((i + 1) * 360) / SLICES - 90) * (Math.PI / 180);
  const p = (a: number) => `${(R * Math.cos(a)).toFixed(2)} ${(R * Math.sin(a)).toFixed(2)}`;
  return `M0 0 L${p(a0)} A${R} ${R} 0 0 1 ${p(a1)} Z`;
}

function Wheel({ angle, spinning }: { angle: number; spinning: boolean }) {
  return (
    <div className="relative mx-auto aspect-square w-64 max-w-full md:w-72">
      {/* 위쪽 화살표: 바퀴는 돌아도 이것은 가만히 있습니다. */}
      <svg viewBox="0 0 24 24" className="absolute left-1/2 top-0 z-10 h-8 w-8 -translate-x-1/2 -translate-y-1" aria-hidden="true">
        <path d="M12 22 3 4h18z" className="fill-amber stroke-night" strokeWidth="1.5" strokeLinejoin="round" />
      </svg>
      <svg
        viewBox="-108 -108 216 216"
        className="h-full w-full drop-shadow-[0_8px_24px_rgba(0,0,0,0.5)]"
        style={{
          transform: `rotate(${angle}deg)`,
          transition: spinning ? `transform ${SPIN_MS}ms cubic-bezier(0.12, 0.6, 0.1, 1)` : "none",
        }}
        aria-hidden="true"
      >
        <circle r="106" className="fill-night-raised stroke-amber" strokeWidth="3" />
        {Array.from({ length: SLICES }, (_, i) => (
          <path key={i} d={slicePath(i)} className={i % 2 ? "fill-night-card" : "fill-amber/80"} stroke="#14120f" strokeWidth="1.5" />
        ))}
        {/* 가장자리 전구 */}
        {Array.from({ length: SLICES * 2 }, (_, i) => {
          const a = ((i * 360) / (SLICES * 2) - 90) * (Math.PI / 180);
          return <circle key={i} cx={(R - 5) * Math.cos(a)} cy={(R - 5) * Math.sin(a)} r="1.8" className="fill-ivory" />;
        })}
        <circle r="16" className="fill-night stroke-amber" strokeWidth="3" />
        <circle r="5" className="fill-amber" />
      </svg>
    </div>
  );
}

export function RoulettePicker() {
  const t = useText();
  const { state, reload } = useSools();
  const [spinning, setSpinning] = useState(false);
  const [angle, setAngle] = useState(0);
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
    const chosen = items[pickIndex(items.length)];
    setResult(null);
    setSpinning(true);
    setAngle((a) => nextAngle(a));
    timer.current = setTimeout(() => {
      setSpinning(false);
      setResult(chosen);
    }, SPIN_MS);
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
        <div className="flex flex-col items-center gap-8">
          <Wheel angle={angle} spinning={spinning} />
          <button
            type="button"
            onClick={spin}
            disabled={spinning}
            className="min-h-12 rounded-pill bg-amber px-10 font-semibold text-night disabled:opacity-40"
          >
            {spinning ? t.rouletteSpinning : result ? t.rouletteAgain : t.rouletteSpin}
          </button>
        </div>
      )}

      {result && (
        <div aria-live="polite" className="mx-auto max-w-xl space-y-4">
          <p className="text-center font-title text-2xl font-bold text-amber md:text-3xl">{result.name}</p>
          <SoolCard sool={result} all={items} />
        </div>
      )}
    </section>
  );
}
