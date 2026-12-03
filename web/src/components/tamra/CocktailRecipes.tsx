"use client";
// 경험하기 화면 아래: 제주 술 칵테일 레시피 카드(lib/cocktails.ts). 체험 카드와 같은 모양의 상자에
// 재료(분량) · 만드는 순서 · 원문 링크를 보여 줍니다. 고른 언어를 따릅니다.
import { useLang } from "@/hooks/useLang";
import { COCKTAILS_CHECKED, cocktailsFor } from "@/lib/cocktails";
import { textFor } from "@/lib/lang";
import { sectionHead } from "./ui";

export function CocktailRecipes() {
  const lang = useLang();
  const t = textFor(lang);
  const cocktails = cocktailsFor(lang);
  return (
    <section aria-labelledby="cocktail-title" className="space-y-6">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h2 id="cocktail-title" className="font-title text-3xl font-bold">
            {t.cocktailTitle}
          </h2>
          <p className="text-ash">{t.cocktailLead}</p>
        </div>
        <p className="text-sm text-ash">{t.cocktailChecked(cocktails.length, COCKTAILS_CHECKED)}</p>
      </div>

      <ul className="grid gap-6 md:grid-cols-3">
        {cocktails.map((c) => (
          <li key={c.name} className="flex flex-col gap-4 rounded-soft border border-night-line bg-night-card p-6">
            <div className="space-y-1">
              <p className="text-sm font-semibold text-amber">{c.base}</p>
              <h3 className="font-title text-2xl font-bold">{c.name}</h3>
            </div>
            <dl className="grid grid-cols-[4.5rem_1fr] gap-x-3 gap-y-2 text-sm">
              <dt className="text-ash">{t.cocktailBy}</dt>
              <dd>{c.by}</dd>
              {c.glass && (
                <>
                  <dt className="text-ash">{t.cocktailGlass}</dt>
                  <dd>{c.glass}</dd>
                </>
              )}
            </dl>
            <div className="space-y-2">
              <h4 className="text-sm font-semibold text-ash">{t.cocktailIngredients}</h4>
              <ul className="space-y-1 text-sm">
                {c.ingredients.map((i) => (
                  <li key={i.name} className="flex justify-between gap-3 border-b border-night-line/60 pb-1">
                    <span>{i.name}</span>
                    <span className="text-ivory-muted">{i.amount}</span>
                  </li>
                ))}
              </ul>
            </div>
            <div className="space-y-2">
              <h4 className="text-sm font-semibold text-ash">{t.cocktailSteps}</h4>
              <ol className="list-decimal space-y-1 pl-5 text-sm leading-relaxed text-ivory-muted">
                {c.steps.map((s) => (
                  <li key={s}>{s}</li>
                ))}
              </ol>
            </div>
            {c.note && <p className="text-xs text-ash">{c.note}</p>}
            <a
              href={c.source.url}
              target="_blank"
              rel="noopener noreferrer"
              className="mt-auto border-t border-night-line pt-4 text-sm text-amber hover:underline"
            >
              {t.cocktailSource(c.source.outlet, c.source.date)}
            </a>
          </li>
        ))}
      </ul>

      <p className="text-sm text-ash">{t.cocktailNotice}</p>
    </section>
  );
}
