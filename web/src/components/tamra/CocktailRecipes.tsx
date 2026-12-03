"use client";
// 추천 화면 맨 아래: 제주 술로 만드는 홈 칵테일 카드(이름 · 바탕 술 사진 · 재료 비율 · 만드는 법 · 팁).
// 데이터는 lib/cocktails.ts(앱 안 임시 데이터)라 서버를 부르지 않습니다. 고른 언어를 따라야 해서 브라우저에서 그립니다.
// 상품 사진은 git 에 없어 없는 PC 에서는 못 불러올 수 있습니다. 그때는 사진 칸을 빼고 글만 보여 줍니다.
import Image from "next/image";
import { useState } from "react";
import { useLang } from "@/hooks/useLang";
import { textFor } from "@/lib/lang";
import { cocktailPhoto, cocktailsFor, type Cocktail } from "@/lib/cocktails";
import { sectionHead } from "./ui";

export function CocktailRecipes() {
  const lang = useLang();
  const t = textFor(lang);
  const cocktails = cocktailsFor(lang);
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
      <p className="text-sm text-ash">{t.cocktailNote}</p>
    </section>
  );
}

function CocktailCard({ cocktail: c }: { cocktail: Cocktail }) {
  const t = textFor(useLang());
  const [photoFailed, setPhotoFailed] = useState(false);
  return (
    <article className="flex h-full overflow-hidden rounded-soft border border-night-line bg-night-card">
      {!photoFailed && (
        <div className="tamra-bottle-stage relative w-24 shrink-0">
          <Image
            src={cocktailPhoto(c)}
            alt={c.soolName}
            fill
            sizes="96px"
            className="object-contain px-2 py-4"
            onError={() => setPhotoFailed(true)}
          />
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
