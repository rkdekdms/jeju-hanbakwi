// 첫 화면(/): 제주 양조장 지도 + 제주의 술(서버 /sools).
// 화면 조립만 하고, 불러오기 · 지도 · 카드는 SoolExplorer(→ hooks/useSools → lib/api.ts)가 맡습니다.
import { SoolExplorer } from "@/components/tamra/SoolExplorer";

export default function MapHomePage() {
  return <SoolExplorer />;
}
