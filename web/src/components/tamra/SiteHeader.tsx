"use client";
// 사이트 머리: 학습용 표시 → 이름(로고) + 메뉴 + 언어 고르기(맨 오른쪽).
// 문구가 고른 언어를 따라야 해서 layout(서버)에서 떼어 냈습니다.
import Link from "next/link";
import { useText } from "@/hooks/useLang";
import { BrandLogo } from "./BrandLogo";
import { LanguageSwitch } from "./LanguageSwitch";
import { SiteNav } from "./SiteNav";
import { pageWidth } from "./ui";

export function SiteHeader() {
  const t = useText();
  return (
    <>
      <p className="bg-night-raised px-4 py-2 text-center text-sm text-ivory-muted">{t.learningNotice}</p>

      {/* 넓은 화면: 로고 · 알약 메뉴 · 언어가 한 줄. 휴대폰: 윗줄은 로고 · 언어, 메뉴는 아래 가로 꽉 찬 탭(SiteNav tabs)으로
          나눠서 작은 글씨 메뉴를 오른쪽 위에 욱여넣지 않습니다. */}
      <header className={`${pageWidth} flex items-center justify-between gap-2 py-4 sm:gap-4 sm:py-6`}>
        {/* 로고를 누르면 지도(첫 화면)로 갑니다. */}
        <Link href="/" className="shrink-0">
          <BrandLogo name={t.name} className="h-9 w-auto sm:h-12 md:h-14" />
        </Link>
        <div className="flex items-center gap-1 sm:gap-2">
          <SiteNav />
          <LanguageSwitch />
        </div>
      </header>
      <div className={`${pageWidth} sm:hidden`}>
        <SiteNav variant="tabs" />
      </div>
    </>
  );
}
