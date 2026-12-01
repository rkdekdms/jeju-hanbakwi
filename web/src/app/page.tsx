// 첫 화면(/): 양조장 지도 + 제주의 술(서버 /sools) → 탐라아라길 양조장 소개.
// 음식으로 찾기(/pairing) · 경험하기(/visit)는 첫 화면에 두지 않고 위 메뉴에서만 들어갑니다.
// 지도 · 제주의 술은 서버(hooks/useSools → lib/api.ts)에서, 양조장 소개는 아직 임시 데이터(lib/brewery.ts)에서 읽습니다.
import { BrewerySection } from "@/components/tamra/BrewerySection";
import { SoolExplorer } from "@/components/tamra/SoolExplorer";

export default function TamraPage() {
  return (
    <div className="space-y-28">
      <SoolExplorer />
      <BrewerySection />
    </div>
  );
}
