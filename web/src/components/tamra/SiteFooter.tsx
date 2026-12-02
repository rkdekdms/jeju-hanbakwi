"use client";
// 사이트 맨 아래 정보칸: 로고 · 양조장 소개 · 걸어온 길 · 자료 출처 · 학습용 표시, 그리고 음주 경고 문구.
// 고른 언어를 따라야 해서 브라우저 쪽 부품입니다. 앱 widgets/site_footer.dart 와 같은 내용입니다.
import { useText } from "@/hooks/useLang";
import { BrandLogo } from "./BrandLogo";
import { pageWidth } from "./ui";

export function SiteFooter() {
  const t = useText();
  return (
    <footer className="border-t border-night-line bg-black/40">
      <div className={`${pageWidth} grid gap-8 py-12 text-sm text-ash md:grid-cols-[auto_1fr_1fr_1fr] md:gap-12`}>
        <BrandLogo name={t.name} className="h-10 w-auto" />
        <div className="space-y-2">
          <p className="font-bold text-ivory">{t.footerCompany}</p>
          <p>{t.footerAbout}</p>
        </div>
        <div className="space-y-2">
          <p>{t.footerHistory}</p>
          <p>{t.footerPlace}</p>
        </div>
        <div className="space-y-2">
          <p>{t.footerData}</p>
          <p>
            {t.learningNotice}
            <br />
            {t.footerCopyright}
          </p>
        </div>
      </div>
      <div className="border-t border-night-line">
        <p className={`${pageWidth} py-5 text-xs leading-relaxed text-ash`}>{t.drinkWarning}</p>
      </div>
    </footer>
  );
}
