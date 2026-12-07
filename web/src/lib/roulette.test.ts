import { describe, expect, it } from "vitest";
import { pickIndex, spinDelay, spinFrames } from "./roulette";

describe("roulette", () => {
  it("pickIndex 는 범위 안의 번호를, 빈 목록이면 -1 을 줍니다", () => {
    expect(pickIndex(0)).toBe(-1);
    expect(pickIndex(5, () => 0)).toBe(0);
    expect(pickIndex(5, () => 0.999999)).toBe(4);
    expect(pickIndex(5, () => 1)).toBe(4);
  });

  it("spinFrames 는 같은 술이 연달아 나오지 않고 모두 범위 안에 있습니다", () => {
    for (let n = 2; n <= 6; n++) {
      for (let k = 0; k < 50; k++) {
        const f = spinFrames(n);
        expect(f.length).toBeGreaterThan(1);
        f.forEach((v, i) => {
          expect(v).toBeGreaterThanOrEqual(0);
          expect(v).toBeLessThan(n);
          if (i > 0) expect(v).not.toBe(f[i - 1]);
        });
      }
    }
  });

  it("마지막 칸이 뽑힌 술입니다(rng 를 정하면 결과도 정해짐)", () => {
    const f = spinFrames(10, () => 0.5);
    expect(f[f.length - 1]).toBe(5);
  });

  it("술이 하나면 그 술만, 없으면 빈 목록", () => {
    expect(spinFrames(1)).toEqual([0]);
    expect(spinFrames(0)).toEqual([]);
  });

  it("spinDelay 는 점점 길어집니다", () => {
    expect(spinDelay(15)).toBeGreaterThan(spinDelay(0));
  });
});
