// 탐라아라길 소개 화면(/about). 위 메뉴의 "탐라아라길"과 첫 화면의 소개 띠에서 들어옵니다.
// 양조장 소개는 아직 임시 데이터(lib/brewery.ts)에서 읽습니다.
import type { Metadata } from "next";
import { BrewerySection } from "@/components/tamra/BrewerySection";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.aboutTitle };

export default function AboutPage() {
  return <BrewerySection />;
}
