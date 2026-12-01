// 경험하기 화면(/visit). 위 메뉴에서만 들어옵니다.
// 체험 목록은 아직 서버에 없는 안내 문구라 이 화면에 그대로 둡니다.
import type { Metadata } from "next";
import { sectionHead, sectionTitle } from "@/components/tamra/ui";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.visitTitle };

const EXPERIENCES = [
  { title: "제주 재료 블렌딩 수업", body: "제주 농산물로 내 취향의 전통주를 설계해 봅니다 · 성인 대상 교육" },
  { title: "양조장 견학", body: "술 빚는 공간과 도구를 둘러봅니다" },
  { title: "오메기떡 만들기", body: "술의 시작인 좁쌀 떡을 직접 빚어 봅니다" },
];

export default function VisitPage() {
  return (
    <section aria-labelledby="visit-title" className="space-y-4">
      <div className={sectionHead}>
        <h1 id="visit-title" className={sectionTitle}>
          {TAMRA.visitTitle}
        </h1>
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
  );
}
