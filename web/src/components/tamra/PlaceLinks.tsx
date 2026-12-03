"use client";
// 곳의 홈페이지 · 인스타그램을 글자 대신 로고(동그란 아이콘 버튼)로 보여 줍니다.
// 아이콘은 라이브러리 없이 SVG 로 직접 그립니다(인스타그램은 둥근 네모 + 동그라미 + 점 모양).
// 화면 읽기 프로그램을 위해 aria-label 에 "홈페이지" · "인스타그램" 글자를 둡니다.
import { useText } from "@/hooks/useLang";

const button =
  "flex h-11 w-11 items-center justify-center rounded-pill border border-night-line text-ivory-muted transition-colors hover:border-amber hover:text-amber";

export function PlaceLinks({ homepage, instagram }: { homepage: string; instagram: string }) {
  const t = useText();
  if (!homepage && !instagram) return null;
  return (
    <div className="flex gap-3">
      {homepage && (
        <a href={homepage} target="_blank" rel="noopener noreferrer" aria-label={t.visitHomepage} title={t.visitHomepage} className={button}>
          <GlobeIcon />
        </a>
      )}
      {instagram && (
        <a href={instagram} target="_blank" rel="noopener noreferrer" aria-label={t.visitInstagram} title={t.visitInstagram} className={button}>
          <InstagramIcon />
        </a>
      )}
    </div>
  );
}

function GlobeIcon() {
  return (
    <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden="true">
      <circle cx="12" cy="12" r="9" />
      <path d="M3 12h18M12 3c2.5 2.6 3.8 5.6 3.8 9s-1.3 6.4-3.8 9c-2.5-2.6-3.8-5.6-3.8-9S9.5 5.6 12 3z" />
    </svg>
  );
}

function InstagramIcon() {
  return (
    <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden="true">
      <rect x="3" y="3" width="18" height="18" rx="5" />
      <circle cx="12" cy="12" r="4.2" />
      <circle cx="17.4" cy="6.6" r="1.1" fill="currentColor" stroke="none" />
    </svg>
  );
}
