"use client";
// 지도 아래 "내 위치에서 가까운 양조장": 버튼을 누르면 브라우저에 위치를 묻고, 지금 지도에 있는 양조장(갈래 · 검색어 반영)을
// 직선거리 가까운 순으로 몇 곳 보여 줍니다. 한 곳을 누르면 지도에서 그 양조장을 고른 것과 같습니다.
// 묻는 중 · 거절 · 못 찾음 · 제주 밖 · 양조장 없음을 따로 안내합니다.
import { useMemo } from "react";
import { useMyLocation } from "@/hooks/useMyLocation";
import { useText } from "@/hooks/useLang";
import { formatKm, isInJeju, nearestBreweries } from "@/lib/nearby";
import type { BreweryPin } from "@/lib/sool";
import { nightChip } from "./ui";

export function NearbyBreweries({ pins, onSelect }: { pins: BreweryPin[]; onSelect: (pin: BreweryPin) => void }) {
  const { state, locate, reset } = useMyLocation();
  const t = useText();
  const here = state.status === "ready" ? state.here : null;
  const nearest = useMemo(() => (here ? nearestBreweries(pins, here) : []), [pins, here]);

  if (state.status === "idle" || state.status === "loading") {
    return (
      <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
        <button type="button" className={nightChip(false)} onClick={locate} disabled={state.status === "loading"}>
          {state.status === "loading" ? t.nearbyLoading : t.nearbyButton}
        </button>
        <span className="text-xs text-ash">{t.nearbyPrivacy}</span>
      </div>
    );
  }

  if (state.status === "denied" || state.status === "unavailable") {
    return (
      <div className="flex flex-wrap items-center gap-x-4 gap-y-2" role="alert">
        <p className="text-sm text-amber">{state.status === "denied" ? t.nearbyDenied : t.nearbyUnavailable}</p>
        <button type="button" className={nightChip(false)} onClick={locate}>
          {t.nearbyRetry}
        </button>
      </div>
    );
  }

  return (
    <section aria-labelledby="nearby-title" className="space-y-3 rounded-soft border border-night-line bg-night-card px-5 py-4">
      <div className="flex flex-wrap items-baseline justify-between gap-2">
        <h2 id="nearby-title" className="font-semibold">
          {t.nearbyTitle}
        </h2>
        <button type="button" className="text-sm text-ash hover:text-amber" onClick={reset}>
          {t.nearbyClose}
        </button>
      </div>
      {here && !isInJeju(here) && <p className="text-sm text-amber">{t.nearbyOutside}</p>}
      {nearest.length === 0 ? (
        <p className="text-sm text-ash">{t.nearbyEmpty}</p>
      ) : (
        <ol className="divide-y divide-night-line">
          {nearest.map(({ pin, km }, i) => (
            <li key={pin.key}>
              <button
                type="button"
                onClick={() => onSelect(pin)}
                className="flex w-full items-center gap-3 py-2 text-left hover:text-amber"
                aria-label={t.nearbyPick(pin.name, formatKm(km))}
              >
                <span className="w-5 shrink-0 text-sm text-ash">{i + 1}</span>
                <span className="min-w-0 flex-1">
                  <span className="block truncate">{pin.name}</span>
                  <span className="block truncate text-xs text-ash">{pin.address}</span>
                </span>
                <span className="shrink-0 font-semibold text-amber">{formatKm(km)}</span>
              </button>
            </li>
          ))}
        </ol>
      )}
      <p className="text-xs text-ash">{t.nearbyNote}</p>
    </section>
  );
}
