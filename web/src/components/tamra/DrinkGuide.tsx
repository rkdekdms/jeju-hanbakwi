"use client";
// 재료 칩 + 도감 카드 목록. 칩을 누르면 그 재료로 빚은 술만 남깁니다.
// 고른 재료는 이 화면 안에서만 쓰므로 useState 로 충분합니다. 거르기 계산은 lib/drinks.ts 에 있습니다.
import { useState } from "react";
import { INGREDIENTS, filterByIngredient, type Drink, type Ingredient } from "@/lib/drinks";
import { TAMRA } from "@/lib/brand";
import { DrinkCard } from "./DrinkCard";
import { nightChip } from "./ui";

export function DrinkGuide({ drinks }: { drinks: Drink[] }) {
  const [ingredient, setIngredient] = useState<Ingredient | null>(null);
  const shown = filterByIngredient(drinks, ingredient);

  return (
    <div className="space-y-8">
      <div className="flex flex-wrap gap-2" role="group" aria-label="재료로 거르기">
        <button type="button" className={nightChip(ingredient === null)} aria-pressed={ingredient === null} onClick={() => setIngredient(null)}>
          전체
        </button>
        {INGREDIENTS.map((ing) => (
          <button key={ing} type="button" className={nightChip(ingredient === ing)} aria-pressed={ingredient === ing} onClick={() => setIngredient(ing)}>
            {ing}
          </button>
        ))}
      </div>

      {shown.length === 0 ? (
        <p className="rounded-soft border border-night-line px-6 py-12 text-center text-ash">{TAMRA.noDrinks}</p>
      ) : (
        <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3">
          {shown.map((drink) => (
            <DrinkCard key={drink.id} drink={drink} />
          ))}
        </div>
      )}
    </div>
  );
}
