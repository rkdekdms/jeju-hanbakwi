"use client";
// 경험하기 카드 위 사진.
// - 공식 사진(official): 칸을 꽉 채우고, 사진 위에 "사진 · ○○ 공식 홈페이지"와 원문 링크를 적습니다.
// - 장소 사진(place): 칸을 꽉 채우고, 사진 위에 저작자 · 라이선스와 원본 링크를 적습니다(CC 라이선스 조건).
// - 상품 사진(product): 누끼 사진을 은은한 빛 위에 놓습니다(SoolCard 와 같은 모양).
// 상품 사진은 git 에 없어서 사진이 없는 PC 에서는 못 불러올 수 있습니다. 그때와 사진이 없는 곳(null, 관리자가 새로 넣은 곳)은 사진 자리에 이름만 보여 줍니다.
import Image from "next/image";
import { useState } from "react";
import { useText } from "@/hooks/useLang";
import type { ExperiencePhoto as Photo } from "@/lib/experiences";

// tall: 자세히 보기의 큰 사진. creditLink=false: 카드 전체가 링크일 때(링크 안에 링크를 둘 수 없어 출처를 글자로만 적음)
export function ExperiencePhoto({
  photo,
  place,
  tall = false,
  creditLink = true,
}: {
  photo: Photo | null;
  place: string;
  tall?: boolean;
  creditLink?: boolean;
}) {
  const [failed, setFailed] = useState(false);
  const t = useText();
  const height = tall ? "h-64 md:h-96" : "h-56";

  if (failed || !photo) {
    return (
      <div className={`flex ${height} items-center justify-center bg-night-raised font-title text-2xl text-ash`}>{place}</div>
    );
  }

  const isPlace = photo.kind !== "product"; // 공식 · 장소 사진은 칸을 꽉 채웁니다
  return (
    <div className={`relative ${height} ${isPlace ? "bg-night-raised" : "tamra-bottle-stage"}`}>
      <Image
        src={photo.src}
        alt={photo.alt}
        fill
        sizes={tall ? "(min-width: 768px) 768px, 100vw" : "(min-width: 768px) 50vw, 100vw"}
        className={isPlace ? "object-cover" : "object-contain px-4 pt-5 pb-10"}
        onError={() => setFailed(true)}
      />
      {creditLink ? (
        <a href={photo.page} target="_blank" rel="noopener noreferrer" className="absolute bottom-3 left-3 rounded-pill bg-night/80 px-3 py-1 text-xs text-ivory-muted hover:text-amber">
        {photo.kind === "official"
          ? t.officialPhotoCredit(photo.credit)
          : isPlace
            ? t.placePhotoCredit(photo.credit, photo.license)
            : t.productPhotoCredit}
        </a>
      ) : (
        <span className="absolute bottom-3 left-3 rounded-pill bg-night/80 px-3 py-1 text-xs text-ivory-muted">
        {photo.kind === "official"
          ? t.officialPhotoCredit(photo.credit)
          : isPlace
            ? t.placePhotoCredit(photo.credit, photo.license)
            : t.productPhotoCredit}
        </span>
      )}
    </div>
  );
}
