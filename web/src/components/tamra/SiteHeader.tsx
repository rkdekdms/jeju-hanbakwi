"use client";
// 사이트 머리: 학습용 표시 → 이름(로고) + 메뉴 + 언어 고르기(맨 오른쪽).
// 문구가 고른 언어를 따라야 해서 layout(서버)에서 떼어 냈습니다.
import Link from "next/link";
import { useText } from "@/hooks/useLang";
import { LanguageSwitch } from "./LanguageSwitch";
import { SiteNav } from "./SiteNav";

export function SiteHeader() {
  const t = useText();
  return (
    <>
      <p className="bg-night-raised px-4 py-2 text-center text-sm text-ivory-muted">{t.learningNotice}</p>

      <header className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-4 px-4 py-6">
        {/* 로고를 누르면 지도(첫 화면)로 갑니다. */}
        <Link href="/" className="font-title text-xl font-bold tracking-wider">
          {t.name}
        </Link>
        <div className="flex flex-wrap items-center gap-2">
          <SiteNav />
          <LanguageSwitch />
        </div>
      </header>
    </>
  );
}
