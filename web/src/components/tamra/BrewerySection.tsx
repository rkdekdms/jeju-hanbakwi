// 탐라아라길 양조장 소개: 이름의 뜻 · 걸어온 길 → 꽃술 3종(꽃 피는 달) · 푸드페어링 4종 → 출처.
// 영상에 나온 것만 보여 줍니다. 맛 막대나 도수처럼 확인하지 않은 값은 일부러 넣지 않습니다.
import { COMPANY, FLOWER_SPIRITS, PAIRING_SPIRITS, formatMonths } from "@/lib/brewery";
import { TAMRA } from "@/lib/brand";
import { sectionHead, sectionTitle } from "./ui";

export function BrewerySection() {
  return (
    <section id="brewery" aria-labelledby="brewery-title" className="scroll-mt-6 space-y-10">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h2 id="brewery-title" className={sectionTitle}>
            {COMPANY.name}
          </h2>
          <p className="text-ash">{COMPANY.where}</p>
        </div>
      </div>

      <div className="grid gap-12 lg:grid-cols-2">
        <div className="space-y-10">
          <div className="space-y-3">
            <p className="font-serif text-3xl">
              탐라 <span className="text-amber">+</span> 아락
            </p>
            <p className="leading-relaxed text-ivory-muted">{COMPANY.nameStory}</p>
          </div>

          <ol className="space-y-0 border-l border-night-line">
            {COMPANY.history.map((h) => (
              <li key={h.when} className="relative space-y-1 pb-6 pl-6 last:pb-0">
                {/* 줄 위의 점: 걸어온 길의 한 지점 */}
                <span aria-hidden="true" className="absolute -left-[5px] top-2 h-2.5 w-2.5 rounded-pill bg-amber" />
                <p className="text-sm tracking-widest text-amber">{h.when}</p>
                <p className="leading-relaxed text-ivory-muted">{h.what}</p>
              </li>
            ))}
          </ol>
        </div>

        <div className="space-y-10">
          <div className="space-y-4">
            <h3 className="font-serif text-2xl">{TAMRA.flowerTitle}</h3>
            <ul className="grid gap-4 sm:grid-cols-3">
              {FLOWER_SPIRITS.map((f) => (
                <li key={f.name} className="space-y-3 rounded-soft border border-night-line bg-night-card p-5">
                  <span aria-hidden="true" className="block h-4 w-4 rounded-pill" style={{ background: f.color }} />
                  <p className="font-serif text-xl">{f.name}</p>
                  <div className="space-y-1 text-sm">
                    <p className="text-ash">{f.flower} 피는 때</p>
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
                  </div>
                </li>
              ))}
            </ul>
          </div>

          <div className="space-y-4">
            <h3 className="font-serif text-2xl">{TAMRA.pairingTitle}</h3>
            <ul className="flex flex-wrap gap-2">
              {PAIRING_SPIRITS.map((name) => (
                <li key={name} className="rounded-pill border border-night-line px-4 py-2">
                  {name}
                </li>
              ))}
            </ul>
          </div>

          <p className="text-sm leading-relaxed text-ash">{TAMRA.breweryNotice}</p>
        </div>
      </div>

      <p className="text-sm text-ash">출처: {COMPANY.source}</p>
    </section>
  );
}
