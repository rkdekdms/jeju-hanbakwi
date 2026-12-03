// 경험하기 > 곳 하나의 자세히 보기(/visit/gosori 등). 목록 카드를 누르면 들어옵니다.
// 곳은 몇 개뿐이라 빌드할 때 모두 만들어 두고(generateStaticParams), 목록에 없는 주소는 404 로 보냅니다.
// 본문은 고른 언어를 따라야 해서 VisitPlaceDetail(브라우저)이 그리고, 여기는 탭 제목(한국어 이름)만 정합니다.
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { VisitPlaceDetail } from "@/components/tamra/VisitPlaceDetail";
import { TAMRA } from "@/lib/brand";
import { EXPERIENCE_PLACES, placeBySlug } from "@/lib/experiences";

export const dynamicParams = false;

export function generateStaticParams() {
  return EXPERIENCE_PLACES.map((p) => ({ slug: p.slug }));
}

type Props = { params: Promise<{ slug: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const place = placeBySlug(EXPERIENCE_PLACES, (await params).slug);
  return { title: place ? `${place.name} · ${TAMRA.visitTitle}` : TAMRA.visitTitle };
}

export default async function VisitPlacePage({ params }: Props) {
  const { slug } = await params;
  if (!placeBySlug(EXPERIENCE_PLACES, slug)) notFound();
  return <VisitPlaceDetail slug={slug} />;
}
