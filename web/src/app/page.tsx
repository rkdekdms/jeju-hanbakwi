// 첫 화면(/): 양조장 지도 + 제주의 술(서버 /sools) → 음식으로 찾기(서버 /sools/pairing) → 탐라아라길 양조장 소개 → 경험하기.
// 지도 · 제주의 술 · 음식으로 찾기는 서버(hooks → lib/api.ts)에서, 양조장 소개는 아직 임시 데이터(lib/brewery.ts)에서 읽습니다.
import { BrewerySection } from "@/components/tamra/BrewerySection";
import { PairingSearch } from "@/components/tamra/PairingSearch";
import { sectionHead, sectionTitle } from "@/components/tamra/ui";
import { TAMRA } from "@/lib/brand";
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

      <PairingSearch />

      <BrewerySection />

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
