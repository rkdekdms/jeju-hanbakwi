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

      {/* 휴대폰에서도 로고 · 메뉴 · 언어가 한 줄에 나란히 오도록 줄바꿈하지 않고, 좁은 화면에서는 로고와 메뉴를 작게 합니다.
          (줄바꿈되면 메뉴가 로고 아래로 떨어져 어색해 보였음) 폭 360 휴대폰 + 영어 메뉴까지 한 줄에 들어가는 크기입니다. */}
      <header className={`${pageWidth} flex items-center justify-between gap-2 py-4 sm:gap-4 sm:py-6`}>
        {/* 로고를 누르면 지도(첫 화면)로 갑니다. */}
        <Link href="/" className="shrink-0">
          <BrandLogo name={t.name} className="h-7 w-auto sm:h-12 md:h-14" />
        </Link>
        <div className="flex items-center gap-1 sm:gap-2">
          <SiteNav />
          <LanguageSwitch />
        </div>
      </header>
    </>
  );
}
