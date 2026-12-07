"use client";
// 추천 화면의 "찾는 방법" 타일: 음식으로 · 취향으로 · 선물 고르기 · 홈 칵테일 · 아무거나(룰렛) 중 고른 하나만 아래에 보입니다(한꺼번에 쌓으면 길고 어수선해서).
// 휴대폰에서는 2열(마지막 룰렛은 한 줄 가득), 넓은 화면에서는 한 줄 다섯 개(앱 MethodTiles 와 같은 모양). 처음에는 음식으로.
import { useState, type ReactNode } from "react";
import { useText } from "@/hooks/useLang";
import { CocktailRecipes } from "./CocktailRecipes";
import { GiftPicker } from "./GiftPicker";
import { PairingSearch } from "./PairingSearch";
import { RecommendIntro } from "./RecommendIntro";
import { RoulettePicker } from "./RoulettePicker";
import { TasteQuiz } from "./TasteQuiz";

type Method = "food" | "taste" | "gift" | "cocktail" | "roulette";

// 아이콘은 글자 색(currentColor)을 따르는 선 그림입니다. 라이브러리 없이 필요한 네 개만 둡니다.
function Icon({ children }: { children: ReactNode }) {
  return (
    <svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" className="shrink-0">
      {children}
    </svg>
  );
}

const ICONS: Record<Exclude<Method, "roulette">, ReactNode> = {
  food: (
    <Icon>
      <path d="M7 3v8M4 3v5a3 3 0 0 0 6 0V3M7 11v10M17 21V3c-2.5 1.5-3.5 4-3.5 8h3.5" />
    </Icon>
  ),
  taste: (
    <Icon>
      <path d="M12 20s-7.5-4.6-9-9.4A5 5 0 0 1 12 7a5 5 0 0 1 9 3.6C19.5 15.4 12 20 12 20z" />
    </Icon>
  ),
  gift: (
    <Icon>
      <path d="M4 11h16v9H4zM3 7h18v4H3zM12 7v13M12 7c-2.5 0-4-1-4-2.5S9.5 2 12 7zM12 7c2.5 0 4-1 4-2.5S14.5 2 12 7z" />
    </Icon>
  ),
  cocktail: (
    <Icon>
      <path d="M4 4h16l-8 9zM12 13v7M8 20h8" />
    </Icon>
  ),
};

export function RecommendMethods() {
  const t = useText();
  const [method, setMethod] = useState<Method>("food");
  const methods: { key: Exclude<Method, "roulette">; label: string; hint: string }[] = [
    { key: "food", label: t.recommendByFood, hint: t.recommendHintFood },
    { key: "taste", label: t.recommendByTaste, hint: t.recommendHintTaste },
    { key: "gift", label: t.recommendByGift, hint: t.recommendHintGift },
    { key: "cocktail", label: t.recommendByCocktail, hint: t.recommendHintCocktail },
  ];
  return (
    <div className="space-y-6">
      <RecommendIntro />
      <div role="tablist" className="grid grid-cols-2 gap-2 md:grid-cols-4">
        {methods.map((m) => {
          const selected = method === m.key;
          return (
            <button
              key={m.key}
              type="button"
              role="tab"
              aria-selected={selected}
              onClick={() => setMethod(m.key)}
              className={`flex items-center gap-3 rounded-soft border px-4 py-3 text-left transition-colors ${
                selected ? "border-amber bg-amber/15 text-amber" : "border-night-line text-ivory hover:border-amber"
              }`}
            >
              <span className={selected ? "text-amber" : "text-ash"}>{ICONS[m.key]}</span>
              <span className="min-w-0">
                <span className="block font-semibold">{m.label}</span>
                <span className="block text-xs text-ash">{m.hint}</span>
              </span>
            </button>
          );
        })}
      </div>
      {/* 룰렛은 타일 밑에 한 줄 가득 큰 배너로 둡니다(타일 2×2 는 그대로, 눈에 잘 띄게). */}
      <button
        type="button"
        aria-pressed={method === "roulette"}
        onClick={() => setMethod("roulette")}
        className={`flex w-full items-center gap-4 rounded-soft border-2 px-5 py-4 text-left transition-colors ${
          method === "roulette" ? "border-amber bg-amber text-night" : "border-amber/60 bg-amber/10 text-amber hover:border-amber hover:bg-amber/20"
        }`}
      >
        <span className="text-3xl" aria-hidden="true">
          🎲
        </span>
        <span className="min-w-0">
          <span className="block text-lg font-bold">{t.recommendByRoulette}</span>
          <span className={`block text-sm ${method === "roulette" ? "text-night/80" : "text-ivory-muted"}`}>{t.recommendHintRoulette}</span>
        </span>
      </button>
      <div className="pt-6">
        {method === "food" && <PairingSearch />}
        {method === "taste" && <TasteQuiz />}
        {method === "gift" && <GiftPicker />}
        {method === "cocktail" && <CocktailRecipes />}
        {method === "roulette" && <RoulettePicker />}
      </div>
    </div>
  );
}
