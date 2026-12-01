// 첫 화면(/): 큰 사진 자리 → 양조장 소개 → 알기(술 도감) → 제주의 술 20(공공데이터) → 찾기(양조장) → 경험하기.
// 지금은 임시 데이터(lib/drinks.ts, lib/brewery.ts)를 씁니다. 서버가 생기면 hooks → lib/api.ts 로 바꿉니다.
import { BrewerySection } from "@/components/tamra/BrewerySection";
import { DrinkGuide } from "@/components/tamra/DrinkGuide";
import { sectionHead, sectionTitle } from "@/components/tamra/ui";
import { TAMRA } from "@/lib/brand";
import { COMPANY, FLOWER_SPIRITS, PAIRING_SPIRITS } from "@/lib/brewery";
import { DRINKS } from "@/lib/drinks";
import { SoolList } from "@/components/tamra/SoolList";
import { SOOLS } from "@/lib/sool";

const EXPERIENCES = [
  { title: "제주 재료 블렌딩 수업", body: "제주 농산물로 내 취향의 전통주를 설계해 봅니다 · 성인 대상 교육" },
  { title: "양조장 견학", body: "술 빚는 공간과 도구를 둘러봅니다" },
  { title: "오메기떡 만들기", body: "술의 시작인 좁쌀 떡을 직접 빚어 봅니다" },
];

export default function TamraPage() {
  return (
    <div className="space-y-28">
      <section aria-labelledby="tamra-title">
        {/* 사진이 아직 없어서, 어떤 사진이 들어갈지 적은 자리만 둡니다. */}
        <div className="flex min-h-[28rem] items-end rounded-soft bg-night-raised p-8 md:p-12">
          <div className="max-w-xl space-y-5">
            <p className="text-sm tracking-[0.2em] text-amber">{TAMRA.eyebrow}</p>
            <h1 id="tamra-title" className="font-serif text-4xl font-normal leading-tight md:text-6xl">
              {TAMRA.title}
            </h1>
            <p className="text-lg leading-relaxed text-ivory-muted">{TAMRA.lead}</p>
          </div>
        </div>
        <p className="mt-3 text-sm text-ash">{TAMRA.heroPhoto}</p>
      </section>

      <BrewerySection />

      <section id="know" className="scroll-mt-6 space-y-10">
        <div className={sectionHead}>
          <div className="space-y-2">
            <h2 className={sectionTitle}>{TAMRA.knowTitle}</h2>
            <p className="text-ash">{TAMRA.knowLead}</p>
          </div>
          <p className="max-w-md text-sm text-ash">
            그릇 모양 = 빚는 방식 · 동그라미 = 술 빛깔 · 막대 = 맛
          </p>
        </div>
        <p className="text-sm text-ash">{TAMRA.exampleNotice}</p>
        <DrinkGuide drinks={DRINKS} />
      </section>

      <section id="sool" className="scroll-mt-6 space-y-10">
        <div className={sectionHead}>
          <div className="space-y-2">
            <h2 className={sectionTitle}>{TAMRA.soolTitle}</h2>
            <p className="text-ash">{TAMRA.soolLead}</p>
          </div>
        </div>
        <SoolList sools={SOOLS} />
      </section>

      <section id="find" className="scroll-mt-6 space-y-10">
        <div className={sectionHead}>
          <div className="space-y-2">
            <h2 className={sectionTitle}>{TAMRA.findTitle}</h2>
            <p className="text-ash">{TAMRA.findLead}</p>
          </div>
        </div>
        {/* 영상으로 확인된 탐라아라길 양조장만 올립니다. 다른 양조장은 이름을 지어 넣지 않습니다. */}
        <ul className="border-t border-night-line">
          <li>
            <a href="#brewery" className="flex flex-wrap items-center justify-between gap-4 border-b border-night-line py-6 hover:text-amber">
              <span className="space-y-1">
                <span className="block text-sm tracking-widest text-amber">{COMPANY.where}</span>
                <span className="block font-serif text-2xl">{COMPANY.name}</span>
                <span className="block text-ash">
                  {FLOWER_SPIRITS.map((f) => f.name).join(" · ")} · {PAIRING_SPIRITS.join(" · ")}
                </span>
              </span>
              <span className="text-sm text-amber">{TAMRA.findMore} →</span>
            </a>
          </li>
        </ul>
        <p className="text-sm text-ash">{TAMRA.findOthers}</p>
      </section>

      <section id="visit" className="scroll-mt-6 space-y-4">
        <div className={sectionHead}>
          <h2 className={sectionTitle}>{TAMRA.visitTitle}</h2>
          <p className="text-ash">{TAMRA.visitLead}</p>
        </div>
        <ul>
          {EXPERIENCES.map((exp) => (
            <li key={exp.title} className="space-y-2 border-b border-night-line py-8">
              <p className="font-serif text-2xl">{exp.title}</p>
              <p className="text-ash">{exp.body}</p>
            </li>
          ))}
        </ul>
        <p className="text-sm text-ash">{TAMRA.visitNotice}</p>
      </section>
    </div>
  );
}
