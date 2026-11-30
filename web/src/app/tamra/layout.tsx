// 탐라아라길 화면들의 공통 틀: (나이 확인) → 학습용 표시 → 머리글(이름 + 메뉴) → 본문 → 음주 안내.
// 나이 확인을 틀에 두어서, 상세 화면 주소로 바로 들어와도 먼저 묻습니다.
// 바탕이 어두워서 제주 한 바퀴의 흰 머리글((site)/layout.tsx)과 따로 둡니다.
import type { Metadata } from "next";
import Link from "next/link";
import { AgeGate } from "@/components/tamra/AgeGate";
import { TAMRA } from "@/lib/brand";

// 상세 화면의 탭 제목이 "고소리술 | 탐라아라길" 이 되도록 틀을 정합니다.
export const metadata: Metadata = {
  title: { default: TAMRA.name, template: `%s | ${TAMRA.name}` },
  description: TAMRA.lead,
};

const NAV = [
  { href: "/tamra#brewery", label: TAMRA.breweryNav },
  { href: "/tamra#know", label: TAMRA.knowTitle },
  { href: "/tamra#find", label: TAMRA.findTitle },
  { href: "/tamra#visit", label: TAMRA.visitTitle },
];

export default function TamraLayout({ children }: { children: React.ReactNode }) {
  return (
    <AgeGate>
      <div className="min-h-screen bg-night text-ivory">
        <p className="bg-night-raised px-4 py-2 text-center text-sm text-ivory-muted">{TAMRA.learningNotice}</p>

        <header className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-4 px-4 py-6">
          <Link href="/tamra" className="font-serif text-xl font-semibold tracking-wider">
            {TAMRA.name}
          </Link>
          <nav aria-label="탐라아라길 메뉴" className="flex flex-wrap gap-1">
            {NAV.map((item) => (
              <Link key={item.href} href={item.href} className="px-4 py-3 text-sm hover:text-amber">
                {item.label}
              </Link>
            ))}
          </nav>
        </header>

        <main className="mx-auto w-full max-w-6xl px-4">{children}</main>

        <footer className="mx-auto max-w-6xl space-y-3 px-4 pb-16 pt-28">
          <p className="font-serif text-lg">{TAMRA.footerTitle}</p>
          <p className="text-sm leading-relaxed text-ash">{TAMRA.footerBody}</p>
        </footer>
      </div>
    </AgeGate>
  );
}
