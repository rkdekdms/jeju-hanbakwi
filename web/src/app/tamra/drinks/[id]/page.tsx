// 술 상세: 그릇 그림 → 종류 · 이름 · 재료 → 맛 설명 · 막대 → 곁들이는 음식 → 양조장 찾기.
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronLeft } from "lucide-react";
import { ColorDot, FoodChips } from "@/components/tamra/DrinkCard";
import { TasteBars } from "@/components/tamra/TasteBars";
import { VesselIcon } from "@/components/tamra/VesselIcon";
import { TAMRA } from "@/lib/brand";
import { DRINKS, findDrink } from "@/lib/drinks";

type Props = { params: Promise<{ id: string }> };

// 술이 몇 개 안 되므로 빌드할 때 상세 화면을 미리 만들어 둡니다.
export function generateStaticParams() {
  return DRINKS.map((d) => ({ id: d.id }));
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const drink = findDrink(DRINKS, (await params).id);
  return { title: drink ? drink.name : TAMRA.name };
}

export default async function DrinkPage({ params }: Props) {
  const drink = findDrink(DRINKS, (await params).id);
  if (!drink) notFound();

  return (
    <div className="mx-auto max-w-xl space-y-8">
      <Link href="/tamra#know" className="inline-flex min-h-11 items-center gap-1 text-sm text-ash hover:text-ivory">
        <ChevronLeft size={18} aria-hidden="true" />
        {TAMRA.back}
      </Link>

      <div className="relative flex h-64 items-center justify-center rounded-soft bg-night-raised">
        <VesselIcon method={drink.method} color={drink.color} size={140} />
        <ColorDot color={drink.color} name={drink.colorName} />
      </div>

      <div className="space-y-3">
        <p className="text-sm tracking-widest text-amber">{drink.kind}</p>
        <h1 className="font-serif text-4xl font-normal">{drink.name}</h1>
        <p className="text-ivory-muted">재료 · {drink.ingredientText}</p>
        <p className="leading-relaxed text-ivory-muted">{drink.taste}</p>
      </div>

      <div className="space-y-2">
        <TasteBars levels={drink.levels} />
        <p className="text-xs text-ash">{TAMRA.exampleNotice}</p>
      </div>

      <FoodChips foods={drink.foods} />

      <Link
        href="/tamra#find"
        className="flex min-h-13 items-center justify-center rounded-soft bg-amber font-medium text-night hover:opacity-90"
      >
        {TAMRA.toBrewery}
      </Link>
    </div>
  );
}
