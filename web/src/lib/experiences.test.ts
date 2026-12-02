import { describe, expect, it } from "vitest";
import { EXPERIENCES, EXPERIENCES_CHECKED, EXPERIENCES_EN, experiencesFor, placesOf } from "./experiences";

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

describe("EXPERIENCES_EN", () => {
  const digits = (text: string) => text.replace(/[^0-9]/g, "");
  // 요금은 "1인 30,000원" 처럼 금액 밖의 숫자가 섞여 있어, 쉼표 있는 금액만 뽑아 견줍니다.
  const amounts = (text: string) => text.match(/\d{1,3}(,\d{3})+/g) ?? [];

  it("한국어판과 같은 순서 · 같은 사실(요금 · 시간 · 주소 숫자, 전화, 링크, 사진)", () => {
    expect(EXPERIENCES_EN).toHaveLength(EXPERIENCES.length);
    EXPERIENCES.forEach((ko, i) => {
      const en = EXPERIENCES_EN[i];
      expect(en.contact, ko.title).toBe(ko.contact);
      expect(en.source, ko.title).toBe(ko.source);
      expect({ ...en.photo, alt: "", credit: "", license: "" }, ko.title).toEqual({ ...ko.photo, alt: "", credit: "", license: "" });
      expect(amounts(en.price), ko.title).toEqual(amounts(ko.price));
      expect(digits(en.duration), ko.title).toBe(digits(ko.duration));
      expect(digits(en.address), ko.title).toBe(digits(ko.address));
    });
  });

  it("장소 사진의 저작자 · 라이선스는 바꾸지 않는다(CC 표기 조건)", () => {
    EXPERIENCES.forEach((ko, i) => {
      if (ko.photo.kind !== "place") return;
      expect(EXPERIENCES_EN[i].photo.credit).toBe(ko.photo.credit);
      expect(EXPERIENCES_EN[i].photo.license).toBe(ko.photo.license);
    });
  });

  it("언어에 맞는 목록을 고르고, 운영하는 곳 수는 같다", () => {
    expect(experiencesFor("ko")).toBe(EXPERIENCES);
    expect(experiencesFor("en")).toBe(EXPERIENCES_EN);
    expect(placesOf(EXPERIENCES_EN)).toHaveLength(placesOf(EXPERIENCES).length);
  });
});
