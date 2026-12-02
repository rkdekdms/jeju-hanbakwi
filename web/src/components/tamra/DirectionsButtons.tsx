"use client";
// 길찾기 두 버튼(네이버 지도 · 카카오맵). 같은 너비로 나란히 두고, 앞에 각 서비스 색의 작은 표(N · K)를 붙여 한눈에 구분되게 합니다.
// 지도 말풍선과 "이 양조장 술만 보기" 뒤 칸에서 함께 씁니다. 앱 brewery_map.dart 의 길찾기와 같은 모양입니다.
import { useText } from "@/hooks/useLang";
import { kakaoDirectionsUrl, naverDirectionsUrl, type Place } from "@/lib/directions";

/** 서비스 표: 둥근 네모 안의 굵은 글자 하나. */
function Badge({ letter, className }: { letter: string; className: string }) {
  return (
    <span aria-hidden="true" className={`grid h-5 w-5 shrink-0 place-items-center rounded-[5px] text-[11px] font-black ${className}`}>
      {letter}
    </span>
  );
}

const button =
  "inline-flex min-h-10 items-center justify-center gap-2 rounded-pill border border-night-line px-3 text-sm font-semibold !text-ivory !no-underline transition-colors hover:border-amber";

export function DirectionsButtons({ place }: { place: Place }) {
  const t = useText();
  return (
    <div className="space-y-2">
      <p className="text-xs text-ash">{t.directionsLabel}</p>
      <div className="grid grid-cols-2 gap-2">
        <a className={button} href={naverDirectionsUrl(place)} target="_blank" rel="noopener noreferrer" aria-label={t.directionsNaverA11y}>
          <Badge letter="N" className="bg-naver text-white" />
          {t.directionsNaver}
        </a>
        <a className={button} href={kakaoDirectionsUrl(place)} target="_blank" rel="noopener noreferrer" aria-label={t.directionsKakaoA11y}>
          <Badge letter="K" className="bg-kakao text-kakao-ink" />
          {t.directionsKakao}
        </a>
      </div>
    </div>
  );
}
