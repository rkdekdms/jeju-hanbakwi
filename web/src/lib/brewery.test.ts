import { describe, expect, it } from "vitest";
import { FLOWER_SPIRITS, formatMonths } from "./brewery";

describe("formatMonths", () => {
  it("해를 넘겨 이어지는 달은 한 묶음", () => {
    expect(formatMonths([12, 1, 2, 3])).toBe("12월 ~ 3월");
  });

  it("건너뛴 달이 있으면 묶음을 나눈다", () => {
    expect(formatMonths([5, 6, 9, 10])).toBe("5월 ~ 6월 · 9월 ~ 10월");
  });

  it("한 달만 있으면 그 달만", () => {
    expect(formatMonths([7])).toBe("7월");
  });

  it("빈 목록이면 빈 글", () => {
    expect(formatMonths([])).toBe("");
  });
});

describe("꽃술 데이터", () => {
  it("모든 꽃술에 피는 달이 1~12 안에 있다", () => {
    for (const f of FLOWER_SPIRITS) {
      expect(f.months.length).toBeGreaterThan(0);
      for (const m of f.months) expect(m >= 1 && m <= 12).toBe(true);
    }
  });
});
