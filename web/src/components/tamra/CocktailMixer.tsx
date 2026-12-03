"use client";
// 홈 칵테일 조합 놀이: 술 · 섞을 것 · 마무리를 하나씩 고르면 잔 그림 색이 바뀌고, 세 개를 다 고르면 결과 카드가 나옵니다.
// 계산(잔 모습 · 결과)은 lib/cocktailMix.ts 의 순수 함수가 하고, 여기서는 고른 것만 기억해 그립니다.
// AI 를 쓰지 않고 정해 둔 6가지 배합만 정답이라 서버도 부르지 않습니다.
import { useState } from "react";
import { useLang } from "@/hooks/useLang";
import { textFor } from "@/lib/lang";
import { cocktailsFor } from "@/lib/cocktails";
import {
  EMPTY_PICK,
  FINISHES,
  MIXERS,
  glassLook,
  mixResult,
  type DrinkColor,
  type GlassLook,
  type MixPick,
} from "@/lib/cocktailMix";
import { CocktailCard } from "./CocktailRecipes";
import { nightChip } from "./ui";

// Tailwind 가 찾을 수 있게 클래스 이름을 통째로 적습니다(색 값은 globals.css 의 --color-drink-*).
const FILL: Record<DrinkColor, string> = {
  clear: "fill-drink-clear",
  citrus: "fill-drink-citrus",
  milk: "fill-drink-milk",
  coffee: "fill-drink-coffee",
  sunset: "fill-drink-sunset",
};

export function CocktailMixer() {
  const lang = useLang();
  const t = textFor(lang);
  const cocktails = cocktailsFor(lang);
  const [pick, setPick] = useState<MixPick>(EMPTY_PICK);
  const result = mixResult(pick, cocktails);
  // 같은 칩을 다시 누르면 고른 것을 뺍니다.
  const toggle = <K extends keyof MixPick>(key: K, value: MixPick[K]) =>
    setPick((p) => ({ ...p, [key]: p[key] === value ? null : value }));

  return (
    <div className="space-y-6 rounded-soft border border-night-line bg-night-card p-5 md:p-8">
      <div className="space-y-1">
        <h3 className="font-title text-2xl font-bold">{t.mixTitle}</h3>
        <p className="text-sm text-ash">{t.mixLead}</p>
      </div>
      <div className="flex flex-col gap-6 sm:flex-row sm:items-center">
        <Glass look={glassLook(pick)} label={t.mixGlass} />
        <div className="min-w-0 flex-1 space-y-4">
          <ChipRow label={t.mixStepSool}>
            {cocktails.map((c) => (
              <button
                key={c.soolId}
                type="button"
                aria-pressed={pick.soolId === c.soolId}
                className={nightChip(pick.soolId === c.soolId)}
                onClick={() => toggle("soolId", c.soolId)}
              >
                {c.soolName.split(" · ")[0]}
              </button>
            ))}
          </ChipRow>
          <ChipRow label={t.mixStepMixer}>
            {MIXERS.map((m) => (
              <button
                key={m}
                type="button"
                aria-pressed={pick.mixer === m}
                className={nightChip(pick.mixer === m)}
                onClick={() => toggle("mixer", m)}
              >
                {t.mixMixers[m]}
              </button>
            ))}
          </ChipRow>
          <ChipRow label={t.mixStepFinish}>
            {FINISHES.map((f) => (
              <button
                key={f}
                type="button"
                aria-pressed={pick.finish === f}
                className={nightChip(pick.finish === f)}
                onClick={() => toggle("finish", f)}
              >
                {t.mixFinishes[f]}
              </button>
            ))}
          </ChipRow>
        </div>
      </div>
      <div aria-live="polite" className="space-y-4">
        {result ? (
          <>
            <p className={`font-title text-xl font-bold ${result.kind === "match" ? "text-amber" : "text-ivory"}`}>
              {result.kind === "match" ? t.mixDone(result.cocktail.name) : t.mixNear(result.cocktail.name)}
            </p>
            <div className="max-w-xl">
              <CocktailCard cocktail={result.cocktail} />
            </div>
            <button
              type="button"
              className="inline-flex min-h-11 items-center rounded-pill border border-night-line px-5 text-sm hover:border-amber"
              onClick={() => setPick(EMPTY_PICK)}
            >
              {t.mixReset}
            </button>
          </>
        ) : (
          <p className="text-sm text-ash">{t.mixWaiting}</p>
        )}
      </div>
    </div>
  );
}

function ChipRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="space-y-2">
      <p className="text-sm font-semibold text-ivory-muted">{label}</p>
      <div className="flex flex-wrap gap-2">{children}</div>
    </div>
  );
}

/** 단순한 하이볼 잔 그림. 채운 높이 · 색은 glassLook 이 정합니다. */
function Glass({ look, label }: { look: GlassLook; label: string }) {
  const top = 150 - 120 * look.level; // 잔 바닥 y=150, 안쪽 높이 120
  return (
    <svg viewBox="0 0 120 170" role="img" aria-label={label} className="mx-auto h-48 w-36 shrink-0 sm:mx-0">
      <defs>
        <clipPath id="mix-glass-inside">
          <path d="M22 30 L98 30 L88 150 L32 150 Z" />
        </clipPath>
      </defs>
      <g clipPath="url(#mix-glass-inside)">
        {look.liquid && (
          <rect
            x="0"
            y={top}
            width="120"
            height={150 - top}
            className={`${FILL[look.liquid]} opacity-80 transition-all duration-500`}
          />
        )}
        {look.bottom && (
          <rect x="0" y="118" width="120" height="32" className={`${FILL[look.bottom]} transition-all duration-500`} />
        )}
        {look.liquid && (
          // 얼음 두 조각
          <g className="fill-ivory/30 stroke-ivory/60" strokeWidth="1.5">
            <rect x="40" y={Math.max(top + 4, 60)} width="18" height="18" rx="3" transform="rotate(-12 49 70)" />
            <rect x="62" y={Math.max(top + 14, 72)} width="18" height="18" rx="3" transform="rotate(10 71 82)" />
          </g>
        )}
      </g>
      {/* 잔 테두리 */}
      <path d="M20 28 L100 28 L89 152 L31 152 Z" className="fill-none stroke-ivory-muted" strokeWidth="3" strokeLinejoin="round" />
      <Garnish look={look} />
    </svg>
  );
}

/** 잔 위 장식: 레몬 · 귤은 잔 테두리에 꽂은 동그란 조각, 꿀은 테두리에서 흐르는 방울. */
function Garnish({ look }: { look: GlassLook }) {
  if (look.garnish === "lemon" || look.garnish === "tangerine") {
    const fill = look.garnish === "lemon" ? "fill-drink-lemon" : "fill-drink-citrus";
    return (
      <g>
        <circle cx="96" cy="26" r="15" className={`${fill} stroke-ivory`} strokeWidth="2" />
        <path d="M96 13 L96 39 M83 26 L109 26 M87 17 L105 35 M105 17 L87 35" className="stroke-ivory/70" strokeWidth="1.2" />
      </g>
    );
  }
  if (look.garnish === "honey") {
    return <path d="M30 28 Q30 44 34 48 Q38 44 38 28 Z" className="fill-amber" />;
  }
  return null;
}
