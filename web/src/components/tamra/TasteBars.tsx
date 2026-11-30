// 맛 막대 네 개(단맛 · 신맛 · 묵직함 · 향). 너비 계산은 lib/drinks.ts 의 levelToPercent 가 맡습니다.
import { TASTE_LABELS, levelToPercent, type Drink } from "@/lib/drinks";

export function TasteBars({ levels }: { levels: Drink["levels"] }) {
  return (
    <dl className="space-y-2">
      {TASTE_LABELS.map(({ key, label }) => (
        <div key={key} className="flex items-center gap-3">
          <dt className="w-14 shrink-0 text-sm text-ash">{label}</dt>
          <dd className="h-1.5 flex-1 overflow-hidden rounded-pill bg-night-line">
            {/* 막대 너비만 값에 따라 달라서 style 로 넣습니다. 색은 토큰(bg-amber). */}
            <span className="block h-1.5 rounded-pill bg-amber" style={{ width: `${levelToPercent(levels[key])}%` }} />
            {/* 막대는 눈으로만 보이므로, 화면 읽기 프로그램에는 숫자로 알려 줍니다. */}
            <span className="sr-only">3단계 중 {levels[key]}</span>
          </dd>
        </div>
      ))}
    </dl>
  );
}
