// 경험하기 > 곳 하나의 자세히 보기(/visit/gosori 등). 목록 카드를 누르면 들어옵니다.
// 곳은 관리자가 넣고 숨길 수 있어 빌드할 때 정해 두지 않고, 들어올 때마다 본문(VisitPlaceDetail)이 서버에서 불러옵니다.
// 없거나 숨긴 곳은 본문이 "찾는 곳이 없어요" 안내를 보여 줍니다. 여기는 탭 제목만 정합니다.
import type { Metadata } from "next";
import { VisitPlaceDetail } from "@/components/tamra/VisitPlaceDetail";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.visitTitle };

type Props = { params: Promise<{ slug: string }> };

export default async function VisitPlacePage({ params }: Props) {
  const { slug } = await params;
  return <VisitPlaceDetail slug={slug} />;
}
