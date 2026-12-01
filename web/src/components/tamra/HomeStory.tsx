// 홈(/): 제주 술의 역사 → 그 흐름을 잇는 탐라아라길 → 근거.
// 꾸밈을 줄이고 글 · 여백 · 가는 선으로만 짭니다. 사진은 처음 한 장(오메기떡 삶기, 위키미디어 공용)만 씁니다.
// 역사는 lib/history.ts(항목마다 출처), 탐라아라길은 lib/brewery.ts(회사 소개 영상)에서 읽습니다.
import Image from "next/image";
import Link from "next/link";
import { COMPANY, FLOWER_SPIRITS, formatMonths } from "@/lib/brewery";
import { TAMRA } from "@/lib/brand";
import { JEJU_SOOL_HISTORY } from "@/lib/history";

const label = "text-xs tracking-[0.3em] text-ash";

export function HomeStory() {
  const sources = [...new Map(JEJU_SOOL_HISTORY.flatMap((e) => e.sources).map((s) => [s.url, s])).values()];

  return (
    <div className="space-y-32 break-keep pt-8 md:space-y-40 md:pt-16">
      {/* 1. 첫머리: 왼쪽 큰 제목, 오른쪽 사진 한 장 */}
      <section aria-labelledby="home-title" className="grid items-end gap-12 md:grid-cols-[1.1fr_1fr] md:gap-20">
        <div className="space-y-8">
          <p className={label}>{TAMRA.historyLabel}</p>
          <h1 id="home-title" className="break-keep font-serif text-5xl font-normal leading-[1.25] lg:text-6xl">
            {TAMRA.historyTitleTop}
            <br />
            <span className="text-amber">{TAMRA.historyTitleBottom}</span>
          </h1>
          <p className="max-w-md text-lg leading-relaxed text-ivory-muted">{TAMRA.historyLead}</p>
        </div>
        <figure className="space-y-3">
          <div className="relative aspect-[4/5] overflow-hidden">
            <Image src="/images/visit/omegi.jpg" alt={TAMRA.historyPhotoAlt} fill priority sizes="(min-width: 768px) 45vw, 100vw" className="object-cover" />
          </div>
          <figcaption className="text-xs text-ash">
            {TAMRA.historyPhotoCaption} ·{" "}
            <a href="https://commons.wikimedia.org/wiki/File:Omegi-tteok_preparation.jpg" target="_blank" rel="noopener noreferrer" className="hover:text-amber hover:underline">
              Republic of Korea, CC BY-SA 2.0
            </a>
          </figcaption>
        </figure>
      </section>

      {/* 2. 연표: 왼쪽 때(크게), 오른쪽 제목 · 글. 항목 사이는 가는 선 하나 */}
      <section aria-labelledby="timeline-title" className="space-y-12">
        <h2 id="timeline-title" className={label}>
          {TAMRA.timelineLabel}
        </h2>
        <ol>
          {JEJU_SOOL_HISTORY.map((entry) => (
            <li key={entry.when} className="grid gap-4 border-t border-night-line py-10 md:grid-cols-[14rem_1fr] md:gap-12">
              <p className="font-serif text-3xl text-amber md:text-4xl">{entry.when}</p>
              <div className="max-w-2xl space-y-3">
                <h3 className="font-serif text-2xl font-normal">{entry.title}</h3>
                <p className="leading-loose text-ivory-muted">{entry.body}</p>
              </div>
            </li>
          ))}
        </ol>
      </section>

      {/* 3. 그리고 탐라아라길: 이름의 뜻 · 걸어온 길 · 꽃술 3종 */}
      <section aria-labelledby="tamra-title" className="space-y-16 border-t border-amber/60 pt-16">
        <div className="grid gap-10 md:grid-cols-[14rem_1fr] md:gap-12">
          <p className={label}>{TAMRA.tamraLabel}</p>
          <div className="max-w-2xl space-y-6">
            <h2 id="tamra-title" className="font-serif text-4xl font-normal md:text-5xl">
              {COMPANY.name}
            </h2>
            <p className="text-lg leading-loose text-ivory-muted">
              {COMPANY.nameStory} {TAMRA.tamraBridge}
            </p>
            <p className="text-sm text-ash">{COMPANY.where}</p>
          </div>
        </div>

        <div className="grid gap-10 md:grid-cols-[14rem_1fr] md:gap-12">
          <h3 className={label}>{TAMRA.homeHistoryTitle}</h3>
          <ol className="max-w-2xl space-y-6">
            {COMPANY.history.map((h) => (
              <li key={h.when} className="grid grid-cols-[7rem_1fr] gap-4">
                <span className="font-serif text-amber">{h.when}</span>
                <span className="leading-relaxed text-ivory-muted">{h.what}</span>
              </li>
            ))}
          </ol>
        </div>

        <div className="grid gap-10 md:grid-cols-[14rem_1fr] md:gap-12">
          <h3 className={label}>{TAMRA.flowerTitle}</h3>
          <ul className="grid max-w-2xl gap-8 sm:grid-cols-3">
            {FLOWER_SPIRITS.map((f) => (
              <li key={f.name} className="space-y-2 border-t pt-4" style={{ borderColor: f.color }}>
                <p className="font-serif text-xl">{f.name}</p>
                <p className="text-sm text-ash">
                  {f.flower} 피는 때 · <span className="whitespace-nowrap">{formatMonths(f.months)}</span>
                </p>
              </li>
            ))}
          </ul>
        </div>

        <div className="grid gap-10 md:grid-cols-[14rem_1fr] md:gap-12">
          <span aria-hidden="true" />
          <div className="flex flex-wrap gap-x-8 gap-y-3 text-sm">
            {TAMRA.explore.map((item) => (
              <Link key={item.href} href={item.href} className="border-b border-night-line pb-1 hover:border-amber hover:text-amber">
                {item.title} →
              </Link>
            ))}
          </div>
        </div>
      </section>

      {/* 4. 근거 */}
      <footer className="space-y-3 border-t border-night-line pt-6 text-xs leading-relaxed text-ash">
        <p>{TAMRA.historySourceNote}</p>
        <ul className="space-y-1">
          {sources.map((s) => (
            <li key={s.url}>
              <a href={s.url} target="_blank" rel="noopener noreferrer" className="hover:text-amber hover:underline">
                {s.name}
              </a>
            </li>
          ))}
          <li>탐라아라길: {COMPANY.source}</li>
        </ul>
        <p>{TAMRA.breweryNotice}</p>
      </footer>
    </div>
  );
}
