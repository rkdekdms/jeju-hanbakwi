import { describe, expect, it } from "vitest";
import { distanceKm, formatKm, isInJeju, nearestBreweries } from "./nearby";
import type { BreweryPin } from "./sool";

const pin = (key: string, lat: number, lng: number): BreweryPin => ({
  key,
  name: key,
  lat,
  lng,
  precision: "",
  address: "",
  phone: "",
  sools: [],
});

const jejuCityHall = { lat: 33.4996, lng: 126.5312 };
const seogwipoCityHall = { lat: 33.2541, lng: 126.5601 };

describe("distanceKm", () => {
  it("같은 점은 0", () => expect(distanceKm(jejuCityHall, jejuCityHall)).toBe(0));
  it("제주시청 ↔ 서귀포시청은 직선 약 27km", () => {
    expect(distanceKm(jejuCityHall, seogwipoCityHall)).toBeGreaterThan(26);
    expect(distanceKm(jejuCityHall, seogwipoCityHall)).toBeLessThan(28.5);
  });
  it("어느 쪽에서 재도 같다", () =>
    expect(distanceKm(jejuCityHall, seogwipoCityHall)).toBeCloseTo(distanceKm(seogwipoCityHall, jejuCityHall), 9));
});

describe("nearestBreweries", () => {
  const pins = [pin("서귀포", 33.25, 126.56), pin("제주시", 33.5, 126.53), pin("성산", 33.46, 126.93)];

  it("가까운 순으로 줄 세운다", () => {
    expect(nearestBreweries(pins, jejuCityHall).map((x) => x.pin.key)).toEqual(["제주시", "서귀포", "성산"]);
  });
  it("limit 곳까지만", () => expect(nearestBreweries(pins, jejuCityHall, 2)).toHaveLength(2));
  it("양조장이 없으면 빈 목록", () => expect(nearestBreweries([], jejuCityHall)).toEqual([]));
});

describe("formatKm", () => {
  it("1km 안은 10m 단위", () => {
    expect(formatKm(0.347)).toBe("350m");
    expect(formatKm(0.001)).toBe("10m");
  });
  it("1~100km 는 소수 한 자리", () => expect(formatKm(2.44)).toBe("2.4km"));
  it("100km 넘으면 정수", () => expect(formatKm(452.6)).toBe("453km"));
});

describe("isInJeju", () => {
  it("제주시 · 서귀포시 · 우도는 안", () => {
    expect(isInJeju(jejuCityHall)).toBe(true);
    expect(isInJeju(seogwipoCityHall)).toBe(true);
    expect(isInJeju({ lat: 33.5, lng: 126.95 })).toBe(true);
  });
  it("서울은 밖", () => expect(isInJeju({ lat: 37.5665, lng: 126.978 })).toBe(false));
});
