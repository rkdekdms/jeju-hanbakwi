import type { Metadata, Viewport } from "next";
import { Noto_Serif_KR } from "next/font/google";
import "./globals.css";
import { BRAND } from "@/lib/brand";

// 탐라아라길 제목용 명조. next/font 가 빌드할 때 글꼴을 받아 우리 서버에서 함께 내보냅니다.
// 한글 글자가 많아 미리 받기(preload)는 끕니다. 이름은 globals.css 의 --font-serif 가 이어받습니다.
const serif = Noto_Serif_KR({
  weight: ["400", "600"],
  subsets: ["latin"],
  display: "swap",
  preload: false,
  variable: "--font-noto-serif",
});

export const metadata: Metadata = {
  title: { default: `${BRAND.name} - ${BRAND.tagline}`, template: `%s | ${BRAND.name}` },
  description: BRAND.description,
};

export const viewport: Viewport = { themeColor: "#F26B1D" };

// 맨 바깥 틀은 글꼴만 불러옵니다.
// 머리글(제주 한 바퀴)은 (site)/layout.tsx 에, 탐라아라길의 어두운 틀은 tamra/layout.tsx 에 따로 둡니다.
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
      <body className="min-h-screen antialiased">{children}</body>
    </html>
  );
}
