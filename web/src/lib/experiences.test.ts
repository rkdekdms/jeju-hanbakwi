import { describe, expect, it } from "vitest";
import { EXPERIENCES, EXPERIENCES_CHECKED, placesOf } from "./experiences";

describe("EXPERIENCES", () => {
  it("모든 체험에 원문 링크 · 요금 · 문의처가 있다(실제 정보만 싣기 위해)", () => {
    for (const e of EXPERIENCES) {
      expect(e.source, e.title).toMatch(/^https?:\/\//);
      expect(e.price, e.title).not.toBe("");
      expect(e.contact, e.title).not.toBe("");
    }
  });

  it("확인한 날은 YYYY-MM-DD", () => {
    expect(EXPERIENCES_CHECKED).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  });
});

describe("placesOf", () => {
  it("운영하는 곳을 겹치지 않게, 처음 나온 순서로", () => {
    const list = [
      { ...EXPERIENCES[0], place: "가" },
      { ...EXPERIENCES[0], place: "나" },
      { ...EXPERIENCES[0], place: "가" },
    ];
    expect(placesOf(list)).toEqual(["가", "나"]);
  });
});
