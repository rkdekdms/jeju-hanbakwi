"use client";
// 사이트 맨 아래 정보칸. 술 브랜드 사이트에서 흔한 차례를 따릅니다:
// 회사 정보(로고 · 소개 · 대표 · 주소) → 음주 경고 → 맨 끝 ©. (학습용 표시는 맨 위 띠에 있음)
// 자료 출처는 자료를 보여 주는 지도 화면 아래에 따로 있어 여기에는 겹쳐 적지 않습니다.
// 고른 언어를 따라야 해서 브라우저 쪽 부품입니다. 앱 widgets/site_footer.dart 와 같은 내용입니다.
import Link from "next/link";
import { useText } from "@/hooks/useLang";
import { ADMIN } from "@/lib/brand";
import { BrandLogo } from "./BrandLogo";
import { pageWidth } from "./ui";

export function SiteFooter() {
  const t = useText();
  return (
    <footer className="border-t border-night-line bg-black/40">
      <div className={`${pageWidth} grid gap-8 py-12 text-sm text-ash md:grid-cols-[auto_1fr_1fr] md:gap-12`}>
        <BrandLogo name={t.name} className="h-10 w-auto" />
        <div className="space-y-2">
          <p className="font-bold text-ivory">{t.footerCompany}</p>
          <p>{t.footerAbout}</p>
          <p>{t.footerTrade}</p>
        </div>
        <div className="space-y-2">
          <p>
            {t.footerCeo} · {t.footerPlace}
          </p>
        </div>
      </div>
      <div className="border-t border-night-line">
        <div className={`${pageWidth} space-y-3 py-6 text-xs leading-relaxed text-ash`}>
          <p>{t.drinkWarning}</p>
          {/* 학습용 표시는 화면 맨 위 띠에 늘 있어 여기서는 겹쳐 적지 않습니다. */}
          <p>
            {t.footerCopyright}
            {/* 관리자 화면 들어가는 곳. 눈에 띄지 않게 작게 둡니다(비밀번호가 있어야 쓸 수 있음). */}
            <Link href="/admin" className="ml-3 underline-offset-4 hover:text-amber hover:underline">
              {ADMIN.footerLink}
            </Link>
          </p>
        </div>
      </div>
    </footer>
  );
}
