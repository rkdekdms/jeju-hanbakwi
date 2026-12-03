// "내 위치에서 가까운 양조장": 거리 계산 · 줄 세우기 · 거리 글자. 화면 없이 테스트하려고 순수 함수로 둡니다.
// 위치는 브라우저 안에서만 쓰고 서버로 보내지 않습니다(그래서 서버 주소도 없습니다).
import type { BreweryPin } from "./sool";

export type Point = { lat: number; lng: number };

/** 가까운 순으로 몇 곳까지 보여 줄지 */
export const NEARBY_LIMIT = 5;

/** 두 점 사이 직선거리(km). 지구를 반지름 6371km 공으로 보는 하버사인 공식. 길 따라 가는 거리는 아닙니다. */
export function distanceKm(a: Point, b: Point): number {
  const rad = (d: number) => (d * Math.PI) / 180;
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(h));
}

/** 양조장을 가까운 순으로 줄 세워 앞에서 limit 곳만 돌려줍니다(같은 거리면 원래 순서). */
export function nearestBreweries(pins: BreweryPin[], here: Point, limit = NEARBY_LIMIT): { pin: BreweryPin; km: number }[] {
  return pins
    .map((pin) => ({ pin, km: distanceKm(here, pin) }))
    .sort((a, b) => a.km - b.km)
    .slice(0, limit);
}

/** 1km 안쪽은 10m 단위 "350m", 그 밖은 "2.4km", 100km 넘으면 "120km". */
export function formatKm(km: number): string {
  if (km < 1) return `${Math.max(10, Math.round((km * 1000) / 10) * 10)}m`;
  if (km < 100) return `${km.toFixed(1)}km`;
  return `${Math.round(km)}km`;
}

/** 제주도(마라도 · 우도 · 추자도 포함) 안인지 대략 봅니다. 밖이면 "제주 밖이라 멀어요" 안내를 붙입니다. */
export function isInJeju(p: Point): boolean {
  return p.lat >= 33.0 && p.lat <= 34.1 && p.lng >= 126.0 && p.lng <= 127.0;
}
