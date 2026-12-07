// 추천 화면(/pairing). 위 메뉴의 "추천"으로 들어옵니다.
// 제목 · 방법 타일(음식으로 · 취향으로 · 선물 고르기 · 홈 칵테일) · 제목 줄의 룰렛 버튼은 모두 RecommendMethods 가 조립합니다.
// 화면 조립만 하고, 불러오기 · 결과는 각 컴포넌트(→ hooks → lib/api.ts)가 맡습니다. 탭 제목은 한국어로 둡니다.
import type { Metadata } from "next";
import { RecommendMethods } from "@/components/tamra/RecommendMethods";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.recommendTitle };

export default function RecommendPage() {
  return <RecommendMethods />;
}
