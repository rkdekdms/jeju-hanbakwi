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

  it("장소 사진은 위키미디어 공용 CC 사진이고 저작자 · 라이선스 · 원본 링크가 있다", () => {
    const places = EXPERIENCES.filter((e) => e.photo.kind === "place");
    expect(places.length).toBeGreaterThan(0);
    for (const e of places) {
      expect(e.photo.src, e.title).toMatch(/^\/images\/(visit|sool)\//);
      expect(e.photo.credit, e.title).not.toBe("");
      expect(e.photo.license, e.title).toMatch(/^CC/);
      expect(e.photo.page, e.title).toMatch(/^https:\/\/commons\.wikimedia\.org\//);
    }
  });

  it("공식 사진은 official 폴더(git 제외)에 있고 업체 공식 페이지 링크 · '공식 홈페이지' 출처가 있다", () => {
    for (const e of EXPERIENCES.filter((x) => x.photo.kind === "official")) {
      expect(e.photo.src, e.title).toMatch(/^\/images\/official\//);
      expect(e.photo.credit, e.title).toContain("공식 홈페이지");
      expect(e.photo.page, e.title).toBe(e.source);
    }
  });

  it("상품 사진은 그 양조장 술의 누끼 사진(.png)이고 더술닷컴 링크가 있다", () => {
    for (const e of EXPERIENCES.filter((x) => x.photo.kind === "product")) {
      expect(e.photo.src, e.title).toMatch(/^\/images\/products\/jeju-\d{3}\.png$/);
      expect(e.photo.page, e.title).toMatch(/^https:\/\/thesool\.com\//);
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
