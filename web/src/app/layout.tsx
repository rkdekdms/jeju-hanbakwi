import type { Metadata, Viewport } from "next";
import Link from "next/link";
import { Noto_Serif_KR } from "next/font/google";
import "./globals.css";
import { AgeGate } from "@/components/tamra/AgeGate";
import { TAMRA } from "@/lib/brand";

// 제목용 명조. next/font 가 빌드할 때 글꼴을 받아 우리 서버에서 함께 내보냅니다.
// 한글 글자가 많아 미리 받기(preload)는 끕니다. 이름은 globals.css 의 --font-serif 가 이어받습니다.
const serif = Noto_Serif_KR({
  weight: ["400", "600"],
  subsets: ["latin"],
  display: "swap",
  preload: false,
  variable: "--font-noto-serif",
});

// 상세 화면의 탭 제목이 "고소리술 | 탐라아라길" 이 되도록 틀을 정합니다.
export const metadata: Metadata = {
  title: { default: `${TAMRA.name} - ${TAMRA.title}`, template: `%s | ${TAMRA.name}` },
  description: TAMRA.lead,
};

// 휴대폰 주소창 색을 어두운 바탕(night)에 맞춥니다.
export const viewport: Viewport = { themeColor: "#14120F" };

const NAV = [
  { href: "/#brewery", label: TAMRA.breweryNav },
  { href: "/#know", label: TAMRA.knowTitle },
  { href: "/#find", label: TAMRA.findTitle },
  { href: "/#visit", label: TAMRA.visitTitle },
];

// 사이트 전체 틀: (나이 확인) → 학습용 표시 → 머리글(이름 + 메뉴) → 본문 → 음주 안내.
// 나이 확인을 맨 바깥 틀에 두어서, 어느 주소로 들어와도 먼저 묻습니다.
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko" className={serif.variable}>
      <head>
        {/* Pretendard 글꼴. 불러오지 못하면 globals.css 의 시스템 글꼴로 대체됩니다. */}
        <link
          rel="stylesheet"
          href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css"
        />
      </head>
      <body className="min-h-screen bg-night text-ivory antialiased">
        <AgeGate>
          <p className="bg-night-raised px-4 py-2 text-center text-sm text-ivory-muted">{TAMRA.learningNotice}</p>

          <header className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-4 px-4 py-6">
            <Link href="/" className="font-serif text-xl font-semibold tracking-wider">
              {TAMRA.name}
            </Link>
            <nav aria-label="메뉴" className="flex flex-wrap gap-1">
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
        </AgeGate>
      </body>
    </html>
  );
}
