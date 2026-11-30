// 빚는 방식을 그릇 그림으로 보여 줍니다. 항아리 = 발효, 소줏고리 = 증류, 병 = 약주·과실주.
// 술잔 대신 그릇을 그려서 "마시는 장면" 없이 술의 종류를 구분합니다.
import type { DrinkMethod } from "@/lib/drinks";

const LABELS: Record<DrinkMethod, string> = {
  ferment: "항아리: 발효해 빚는 술",
  distill: "소줏고리: 증류해 내리는 술",
  bottle: "병: 빚어 병에 담는 술",
};

// 선 색은 아이보리 토큰을 그대로 따릅니다(text-ivory → currentColor).
export function VesselIcon({ method, color, size = 120 }: { method: DrinkMethod; color: string; size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 140 140"
      role="img"
      aria-label={LABELS[method]}
      className="text-ivory"
    >
      {method === "ferment" && (
        <>
          <path
            d="M52 18 h36 v10 q30 14 28 54 q-2 40 -36 46 h-20 q-34 -6 -36 -46 q-2 -40 28 -54 z"
            fill={color}
            fillOpacity={0.85}
            stroke="currentColor"
            strokeWidth={1.5}
          />
          <path d="M48 18 h44" stroke="currentColor" strokeWidth={1.5} />
        </>
      )}
      {method === "distill" && (
        <>
          <path d="M30 72 h68 q0 48 -34 58 q-34 -10 -34 -58 z" className="fill-night-raised" stroke="currentColor" strokeWidth={1.5} />
          <path d="M36 72 L46 44 L34 14 h60 L82 44 L92 72 z" className="fill-night-raised" stroke="currentColor" strokeWidth={1.5} />
          <path d="M86 50 l26 12" stroke="currentColor" strokeWidth={1.5} strokeLinecap="round" />
          <circle cx="116" cy="70" r="6" fill={color} />
        </>
      )}
      {method === "bottle" && (
        <path
          d="M60 8 h20 v30 q22 10 22 36 v52 q0 10 -10 10 h-44 q-10 0 -10 -10 v-52 q0 -26 22 -36 z"
          fill={color}
          fillOpacity={0.85}
          stroke="currentColor"
          strokeWidth={1.5}
        />
      )}
    </svg>
  );
}
