// 홈(/)의 본문: 탐라아라길 양조장 이야기.
// 흐름: 큰 이름(첫 화면) → 이름에 담은 뜻 → 걸어온 길(번호 01 · 02 · 03) → 꽃술 3종(넓은 띠) → 둘러보기 → 출처.
// 내용은 회사 과제 소개 영상에 나온 것만 씁니다(lib/brewery.ts). 확인하지 않은 도수 · 원료 · 판매처는 넣지 않습니다.
import Link from "next/link";
import { COMPANY, FLOWER_SPIRITS, formatMonths } from "@/lib/brewery";
import { TAMRA } from "@/lib/brand";

/** 칸 제목 위의 작은 영문 · 한글 머리말 */
const eyebrow = "text-xs tracking-[0.35em] text-amber";

export function HomeStory() {
  return (
    <div className="space-y-28 md:space-y-36">
      {/* 1. 첫 화면: 이름을 크게. 꽃술 세 빛깔을 점으로 놓아 브랜드 색을 미리 보여 줍니다. */}
      <section aria-labelledby="home-title" className="tamra-hero relative flex min-h-[70vh] flex-col items-center justify-center gap-6 rounded-soft px-6 py-20 text-center">
        <p className={eyebrow}>{TAMRA.homeEyebrow}</p>
        <h1 id="home-title" className="font-serif text-6xl font-normal tracking-[0.12em] md:text-8xl">
          {TAMRA.name}
        </h1>
        <p className="font-serif text-2xl text-ivory-muted md:text-3xl">
          탐라 <span className="text-amber">+</span> 아락
        </p>
        <div aria-hidden="true" className="flex gap-3 pt-4">
          {FLOWER_SPIRITS.map((f) => (
            <span key={f.name} className="h-2.5 w-2.5 rounded-pill" style={{ background: f.color }} />
          ))}
        </div>
        <p className="max-w-md text-sm leading-relaxed text-ash">{TAMRA.homeLead}</p>
      </section>

      {/* 2. 이름에 담은 뜻: 가운데 정렬, 짧게 */}
      <section aria-labelledby="name-title" className="mx-auto max-w-2xl space-y-8 text-center">
        <p className={eyebrow}>BRAND STORY</p>
        <h2 id="name-title" className="font-serif text-4xl font-normal md:text-5xl">
          {TAMRA.homeNameTitle}
        </h2>
        <dl className="grid gap-6 sm:grid-cols-2">
          {TAMRA.homeNameParts.map((part) => (
            <div key={part.word} className="space-y-2 border-t border-night-line pt-6">
              <dt className="font-serif text-3xl text-amber">{part.word}</dt>
              <dd className="text-ivory-muted">{part.meaning}</dd>
            </div>
          ))}
        </dl>
        <p className="leading-relaxed text-ivory-muted">{COMPANY.nameStory}</p>
      </section>

      {/* 3. 걸어온 길: 큰 번호 + 짧은 문장 */}
      <section aria-labelledby="history-title" className="space-y-10">
        <div className="space-y-3 text-center">
          <p className={eyebrow}>HISTORY</p>
          <h2 id="history-title" className="font-serif text-4xl font-normal md:text-5xl">
            {TAMRA.homeHistoryTitle}
          </h2>
        </div>
        <ol className="grid gap-10 md:grid-cols-3">
          {COMPANY.history.map((h, i) => (
            <li key={h.when} className="space-y-3 border-t border-night-line pt-6">
              <p className="font-serif text-5xl text-amber/80">{String(i + 1).padStart(2, "0")}</p>
              <p className="text-sm tracking-widest text-amber">{h.when}</p>
              <p className="leading-relaxed text-ivory-muted">{h.what}</p>
            </li>
          ))}
        </ol>
      </section>

      {/* 4. 꽃술 3종: 넓은 띠에 큰 빛깔 동그라미 */}
      <section aria-labelledby="flower-title" className="space-y-10 rounded-soft bg-night-raised px-6 py-16 md:px-12">
        <div className="space-y-3 text-center">
          <p className={eyebrow}>FLOWER SPIRITS</p>
          <h2 id="flower-title" className="font-serif text-4xl font-normal md:text-5xl">
            {TAMRA.flowerTitle}
          </h2>
          <p className="text-ash">{TAMRA.homeFlowerLead}</p>
        </div>
        <ul className="grid gap-10 sm:grid-cols-3">
          {FLOWER_SPIRITS.map((f) => (
            <li key={f.name} className="flex flex-col items-center gap-4 text-center">
              <span
                aria-hidden="true"
                className="h-24 w-24 rounded-pill shadow-[0_0_60px_-10px_currentColor]"
                style={{ background: f.color, color: f.color }}
              />
              <p className="font-serif text-2xl">{f.name}</p>
              <p className="text-sm text-ash">{f.flower} 피는 때</p>
              {/* 달 묶음("5월 ~ 6월")이 중간에서 끊기지 않게, 묶음마다 줄바꿈을 막습니다. */}
              <p className="text-ivory-muted">
                {formatMonths(f.months)
                  .split(" · ")
                  .map((part, i) => (
                    <span key={part} className="whitespace-nowrap">
                      {i > 0 && " · "}
                      {part}
                    </span>
                  ))}
              </p>
            </li>
          ))}
        </ul>
      </section>

      {/* 5. 둘러보기: 사이트의 다른 화면으로 */}
      <section aria-labelledby="explore-title" className="space-y-10">
        <div className="space-y-3 text-center">
          <p className={eyebrow}>EXPLORE</p>
          <h2 id="explore-title" className="font-serif text-4xl font-normal md:text-5xl">
            {TAMRA.exploreTitle}
          </h2>
        </div>
        <ul className="grid gap-6 md:grid-cols-3">
          {TAMRA.explore.map((item) => (
            <li key={item.href}>
              <Link
                href={item.href}
                className="flex h-full flex-col gap-3 rounded-soft border border-night-line bg-night-card p-6 transition-colors hover:border-amber"
              >
                <span className="font-serif text-2xl">{item.title}</span>
                <span className="leading-relaxed text-ivory-muted">{item.body}</span>
                <span className="mt-auto pt-2 text-sm text-amber">바로 가기 →</span>
              </Link>
            </li>
          ))}
        </ul>
      </section>

      {/* 6. 출처 · 안내 */}
      <div className="space-y-2 border-t border-night-line pt-6 text-sm leading-relaxed text-ash">
        <p>{TAMRA.breweryNotice}</p>
        <p>출처: {COMPANY.source}</p>
      </div>
    </div>
  );
}
