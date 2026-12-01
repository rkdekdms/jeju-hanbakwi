// 첫 화면(/): 탐라아라길 소개 띠(한 줄) → 양조장 지도 + 제주의 술(서버 /sools).
// 지도가 주인공이라 소개는 짧게 두고, 자세한 이야기는 /about 에서 봅니다.
import Link from "next/link";
import { SoolExplorer } from "@/components/tamra/SoolExplorer";
import { TAMRA } from "@/lib/brand";

export default function MapHomePage() {
  return (
    <div className="space-y-8">
      <Link
        href="/about"
        className="flex flex-wrap items-center gap-x-3 gap-y-1 rounded-soft border border-night-line bg-night-card px-5 py-3 text-sm transition-colors hover:border-amber"
      >
        <span className="font-serif text-base text-amber">{TAMRA.name}</span>
        <span className="text-ivory-muted">{TAMRA.aboutBanner}</span>
        <span className="ml-auto whitespace-nowrap text-amber">{TAMRA.aboutMore}</span>
      </Link>
      <SoolExplorer />
    </div>
  );
}
