// 홈(/): 탐라아라길 양조장 소개 → 둘러보기(지도 · 음식으로 찾기 · 경험하기로 가는 길).
// 양조장 소개는 아직 임시 데이터(lib/brewery.ts)에서 읽습니다. 지도는 /map, 음식으로 찾기는 /pairing, 체험은 /visit.
import Link from "next/link";
import { BrewerySection } from "@/components/tamra/BrewerySection";
import { sectionHead, sectionTitle } from "@/components/tamra/ui";
import { TAMRA } from "@/lib/brand";

export default function HomePage() {
  return (
    <div className="space-y-24">
      <BrewerySection />

      <section aria-labelledby="explore-title" className="space-y-8">
        <div className={sectionHead}>
          <h2 id="explore-title" className={sectionTitle}>
            {TAMRA.exploreTitle}
          </h2>
        </div>
        <ul className="grid gap-6 md:grid-cols-3">
          {TAMRA.explore.map((item) => (
            <li key={item.href}>
              <Link
                href={item.href}
                className="flex h-full flex-col gap-3 rounded-soft border border-night-line bg-night-card p-6 transition-colors hover:border-amber"
              >
                <span className="font-serif text-2xl">{item.title}</span>
                <span className="leading-relaxed text-ivory-muted">{item.body}</span>
                <span className="mt-auto pt-2 text-sm text-amber">바로 가기 →</span>
              </Link>
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}
