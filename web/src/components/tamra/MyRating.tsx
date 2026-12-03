"use client";
// 술 카드의 "내 별점"(누르는 별 다섯 개)과, 진열장 작은 카드에 붙는 별점 표시.
// 각자 기록용이라 이 브라우저에만 저장하고, 다른 사람의 별점이나 평균은 없습니다.
import { useRatings } from "@/hooks/useRatings";
import { useText } from "@/hooks/useLang";

export function MyRating({ soolId, soolName }: { soolId: string; soolName: string }) {
  const { of, setRating } = useRatings();
  const t = useText();
  const stars = of(soolId);
  return (
    <div className="flex items-center gap-2" role="group" aria-label={t.ratingLabel(soolName)}>
      <span className="text-sm text-ash">{t.ratingMine}</span>
      <div className="flex">
        {[1, 2, 3, 4, 5].map((n) => (
          <button
            key={n}
            type="button"
            aria-label={t.ratingStar(n)}
            aria-pressed={stars >= n}
            // 같은 별을 다시 누르면 별점을 지웁니다.
            onClick={() => setRating(soolId, n)}
            className={`grid size-9 place-items-center text-xl ${stars >= n ? "text-amber" : "text-night-line hover:text-ash"}`}
          >
            ★
          </button>
        ))}
      </div>
    </div>
  );
}

/** 누를 수 없는 표시: 별점을 매긴 술이면 작은 "★4". */
export function RatingMark({ soolId }: { soolId: string }) {
  const { of } = useRatings();
  const t = useText();
  const stars = of(soolId);
  if (!stars) return null;
  return (
    <span className="absolute top-1.5 left-1.5 rounded-pill bg-night/70 px-1.5 text-xs text-amber" aria-label={t.ratingMark(stars)}>
      ★{stars}
    </span>
  );
}
