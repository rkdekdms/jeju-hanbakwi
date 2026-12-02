import type { Metadata, Viewport } from "next";
import Link from "next/link";
import "./globals.css";
import { AgeGate } from "@/components/tamra/AgeGate";
import { SiteNav } from "@/components/tamra/SiteNav";
import { TAMRA } from "@/lib/brand";

// 상세 화면의 탭 제목이 "고소리술 | 탐라아라길" 이 되도록 틀을 정합니다.
export const metadata: Metadata = {
  title: { default: `${TAMRA.name} - ${TAMRA.title}`, template: `%s | ${TAMRA.name}` },
  description: TAMRA.lead,
};

// 휴대폰 주소창 색을 어두운 바탕(night)에 맞춥니다.
export const viewport: Viewport = { themeColor: "#14120F" };

// 사이트 전체 틀: (나이 확인) → 학습용 표시 → 머리글(이름 + 메뉴) → 본문.
// 나이 확인을 맨 바깥 틀에 두어서, 어느 주소로 들어와도 먼저 묻습니다.
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko">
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
            {/* 로고를 누르면 지도(첫 화면)로 갑니다. */}
            <Link href="/" className="font-title text-xl font-bold tracking-wider">
              {TAMRA.name}
            </Link>
            <SiteNav />
          </header>

          <main className="mx-auto w-full max-w-6xl px-4 pb-28">{children}</main>
        </AgeGate>
      </body>
    </html>
  );
}
