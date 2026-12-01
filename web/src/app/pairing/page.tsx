// 음식으로 찾기 화면(/pairing). 위 메뉴에서만 들어옵니다.
// 화면 조립만 하고, 입력 · 불러오기 · 결과는 PairingSearch(→ hooks/usePairing → lib/api.ts)가 맡습니다.
import type { Metadata } from "next";
import { PairingSearch } from "@/components/tamra/PairingSearch";
import { TAMRA } from "@/lib/brand";

export const metadata: Metadata = { title: TAMRA.pairingTitle };

export default function PairingPage() {
  return <PairingSearch />;
}
