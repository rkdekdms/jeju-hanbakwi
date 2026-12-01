// 제주 양조장 지도 화면(/map). 위 메뉴의 "지도"로 들어옵니다.
// 화면 조립만 하고, 불러오기 · 지도 · 카드는 SoolExplorer(→ hooks/useSools → lib/api.ts)가 맡습니다.
import type { Metadata } from "next";
import { SoolExplorer } from "@/components/tamra/SoolExplorer";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.title };

export default function MapPage() {
  return <SoolExplorer />;
}
