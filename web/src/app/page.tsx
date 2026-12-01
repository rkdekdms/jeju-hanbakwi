// 첫 화면(/): 양조장 지도 + 제주의 술(서버 /sools) → 탐라아라길 양조장 소개 → 알기(술 도감) → 경험하기.
// 지도 · 제주의 술은 서버(hooks/useSools → lib/api.ts)에서, 술 도감 · 양조장 소개는 아직 임시 데이터(lib/drinks.ts, lib/brewery.ts)에서 읽습니다.
import { BrewerySection } from "@/components/tamra/BrewerySection";
import { DrinkGuide } from "@/components/tamra/DrinkGuide";
import { sectionHead, sectionTitle } from "@/components/tamra/ui";
import { TAMRA } from "@/lib/brand";
import { DRINKS } from "@/lib/drinks";
import { SoolExplorer } from "@/components/tamra/SoolExplorer";

const EXPERIENCES = [
  { title: "제주 재료 블렌딩 수업", body: "제주 농산물로 내 취향의 전통주를 설계해 봅니다 · 성인 대상 교육" },
  { title: "양조장 견학", body: "술 빚는 공간과 도구를 둘러봅니다" },
  { title: "오메기떡 만들기", body: "술의 시작인 좁쌀 떡을 직접 빚어 봅니다" },
];

export default function TamraPage() {
  return (
    <div className="space-y-28">
      <SoolExplorer />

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
