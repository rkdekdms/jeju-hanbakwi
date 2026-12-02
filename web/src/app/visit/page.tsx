// 경험하기 화면(/visit). 위 메뉴에서만 들어옵니다.
// 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 공식 안내 그대로 보여 줍니다(lib/experiences.ts, 아직 임시 데이터).
// 요금 · 시간은 바뀔 수 있어 카드마다 원문 링크를, 위에는 확인한 날을 둡니다.
// 본문은 고른 언어를 따라야 해서 VisitExperiences(브라우저)가 그리고, 여기는 탭 제목(한국어)만 정합니다.
import type { Metadata } from "next";
import { VisitExperiences } from "@/components/tamra/VisitExperiences";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.visitTitle };

export default function VisitPage() {
  return <VisitExperiences />;
}
