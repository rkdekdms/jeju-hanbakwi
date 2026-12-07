"use client";
// 추천 화면 맨 아래: 제주 술로 만드는 홈 칵테일 카드(이름 · 바탕 술 사진 · 재료 비율 · 만드는 법 · 팁).
// 데이터는 lib/cocktails.ts(앱 안 임시 데이터)라 서버를 부르지 않습니다. 고른 언어를 따라야 해서 브라우저에서 그립니다.
// 사진은 git 에 없어 없는 PC 에서는 못 불러올 수 있습니다. 다듬은 누끼 → 목록 상품 사진 → 사진 칸 없이 글만 순서로 물러납니다.
import Image from "next/image";
import { useState } from "react";
import { useLang } from "@/hooks/useLang";
import { textFor } from "@/lib/lang";
import { cocktailFallbackPhoto, cocktailPhoto, cocktailsFor, type Cocktail } from "@/lib/cocktails";
import { CocktailNotes } from "./CocktailNotes";
import { nightChip, sectionHead } from "./ui";

// 처음에는 이만큼만 보이고 "더 보기"로 나머지를 엽니다(앱 CocktailSection.firstCount 와 같음).
const FIRST_COUNT = 3;

export function CocktailRecipes() {
  const lang = useLang();
  const t = textFor(lang);
  const all = cocktailsFor(lang);
  const [showAll, setShowAll] = useState(false);
  const cocktails = showAll ? all : all.slice(0, FIRST_COUNT);
  return (
    <section aria-labelledby="cocktail-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h2 id="cocktail-title" className="font-title text-3xl font-bold md:text-4xl">
            {t.cocktailTitle}
          </h2>
          <p className="text-ash">{t.cocktailLead}</p>
        </div>
      </div>
      <ul className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {cocktails.map((c) => (
          <li key={c.soolId}>
            <CocktailCard cocktail={c} />
          </li>
        ))}
      </ul>
      {cocktails.length < all.length && (
        <div className="flex justify-center">
          <button type="button" className={nightChip(false)} onClick={() => setShowAll(true)}>
            {t.shelfMore(cocktails.length, all.length)}
          </button>
        </div>
      )}
      <p className="text-sm text-ash">{t.cocktailNote}</p>
      <CocktailNotes />
    </section>
  );
}

function CocktailCard({ cocktail: c }: { cocktail: Cocktail }) {
  const t = textFor(useLang());
  // 0: 다듬은 누끼 → 1: 목록 상품 사진 → 2: 사진 칸 없이 글만
  const [photoStep, setPhotoStep] = useState(0);
  const photo = photoStep === 0 ? cocktailPhoto(c) : cocktailFallbackPhoto(c);
  return (
    <article className="flex h-full overflow-hidden rounded-soft border border-night-line bg-night-card">
      {photoStep < 2 && (
        <div className="tamra-bottle-stage flex w-32 shrink-0 items-center">
          {/* 사진 칸 높이를 정해 둡니다. 카드 높이(글 길이)를 따라가면 글이 긴 카드의 길쭉한 병만 커 보여서입니다. */}
          <div className="relative h-52 w-full">
            <Image
              key={photo}
              src={photo}
              alt={c.soolName}
              fill
              sizes="128px"
              className="object-contain px-2"
              onError={() => setPhotoStep((s) => s + 1)}
            />
          </div>
        </div>
      )}
      <div className="flex flex-1 flex-col gap-3 p-5">
        <div>
          <p className="text-xs text-ash">{c.style}</p>
          <h3 className="font-title text-2xl font-bold">{c.name}</h3>
          <p className="text-sm text-ash">
            {t.cocktailBase} · {c.soolName}
          </p>
        </div>
        <p className="text-sm font-semibold text-amber">{c.ingredients.join(" · ")}</p>
        <p className="text-sm leading-relaxed">{c.method}</p>
        <p className="mt-auto text-sm leading-relaxed text-ivory-muted">
          <span className="text-ash">{t.cocktailTip} · </span>
          {c.tip}
        </p>
      </div>
    </article>
  );
}
