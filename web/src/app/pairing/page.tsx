// 추천 화면(/pairing). 위 메뉴의 "추천"으로 들어옵니다.
// 위: 음식에 맞는 제주 술(PairingSearch) · 아래: 나에게 맞는 제주 술(TasteQuiz, 취향 추천). 둘 다 3가지씩.
// 화면 조립만 하고, 불러오기 · 결과는 각 컴포넌트(→ hooks → lib/api.ts)가 맡습니다.
import type { Metadata } from "next";
import { PairingSearch } from "@/components/tamra/PairingSearch";
import { TasteQuiz } from "@/components/tamra/TasteQuiz";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.recommendTitle };

export default function RecommendPage() {
  return (
    <div className="space-y-20">
      <header className="space-y-2">
        <h1 className="font-serif text-4xl font-normal md:text-5xl">{TAMRA.recommendTitle}</h1>
        <p className="text-ivory-muted">{TAMRA.recommendLead}</p>
      </header>
      <PairingSearch />
      <TasteQuiz />
    </div>
  );
}
