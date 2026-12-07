import { describe, expect, it } from "vitest";
import { nextAngle, pickIndex } from "./roulette";

describe("roulette", () => {
  it("pickIndex 는 범위 안의 번호를, 빈 목록이면 -1 을 줍니다", () => {
    expect(pickIndex(0)).toBe(-1);
    expect(pickIndex(5, () => 0)).toBe(0);
    expect(pickIndex(5, () => 0.999999)).toBe(4);
    expect(pickIndex(5, () => 1)).toBe(4);
  });

  it("nextAngle 은 늘 앞으로, 최소 다섯 바퀴 이상 돕니다", () => {
    for (let i = 0; i < 50; i++) {
      const a = nextAngle(100);
      expect(a).toBeGreaterThanOrEqual(100 + 1800);
      expect(a).toBeLessThan(100 + 1800 + 360);
    }
    expect(nextAngle(0, () => 0)).toBe(1800);
  });
});
