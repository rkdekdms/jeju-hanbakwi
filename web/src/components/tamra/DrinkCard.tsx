// 도감 카드 한 장: 그릇 그림 + 빛깔 → 종류 · 이름 · 재료 · 맛 설명 → 맛 막대 → 곁들이는 음식.
import Link from "next/link";
import type { Drink } from "@/lib/drinks";
import { TasteBars } from "./TasteBars";
import { VesselIcon } from "./VesselIcon";

export function DrinkCard({ drink }: { drink: Drink }) {
  return (
    <article className="flex flex-col overflow-hidden rounded-soft border border-night-line bg-night-card">
      <div className="relative flex h-56 items-center justify-center bg-night-raised">
        <VesselIcon method={drink.method} color={drink.color} />
        <ColorDot color={drink.color} name={drink.colorName} />
      </div>

      <div className="flex flex-1 flex-col gap-3 p-6">
        <p className="text-sm tracking-widest text-amber">{drink.kind}</p>
        <h3 className="font-serif text-2xl font-semibold">
          {/* 카드 전체 대신 이름에 링크를 걸어, 화면 읽기 프로그램이 링크를 한 번만 읽게 합니다. */}
          <Link href={`/tamra/drinks/${drink.id}`} className="hover:underline">
            {drink.name}
          </Link>
        </h3>
        <p className="text-sm text-ivory-muted">재료 · {drink.ingredientText}</p>
        <p className="leading-relaxed text-ivory-muted">{drink.taste}</p>

        <div className="pt-1">
          <TasteBars levels={drink.levels} />
        </div>

        <FoodChips foods={drink.foods} />
      </div>
    </article>
  );
}

export function ColorDot({ color, name }: { color: string; name: string }) {
  return (
    <span className="absolute bottom-4 left-5 flex items-center gap-2 text-xs text-ash">
      <span className="h-3.5 w-3.5 rounded-pill border border-night-line" style={{ background: color }} />
      {name}
    </span>
  );
}

export function FoodChips({ foods }: { foods: string[] }) {
  return (
    <div className="mt-auto space-y-2 border-t border-night-line pt-4">
      <p className="text-sm text-ash">곁들이는 제주 음식</p>
      <ul className="flex flex-wrap gap-2">
        {foods.map((food) => (
          <li key={food} className="rounded-pill border border-night-line px-3 py-1.5 text-sm">
            {food}
          </li>
        ))}
      </ul>
    </div>
  );
}
