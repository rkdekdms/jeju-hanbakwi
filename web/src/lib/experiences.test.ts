import { describe, expect, it } from "vitest";
import {
  EXPERIENCE_PLACES,
  EXPERIENCE_PLACES_EN,
  EXPERIENCES_CHECKED,
  experiencesFor,
  placeBySlug,
  programCount,
} from "./experiences";

describe("EXPERIENCE_PLACES", () => {
  it("모든 곳에 원문 링크 · 체험 꼬리표 · 프로그램이 있고, 프로그램마다 요금 · 시간이 있다(실제 정보만 싣기 위해)", () => {
    for (const p of EXPERIENCE_PLACES) {
      expect(p.source, p.name).toMatch(/^https?:\/\//);
      expect(p.kinds.length, p.name).toBeGreaterThan(0);
      expect(p.programs.length, p.name).toBeGreaterThan(0);
      for (const g of p.programs) {
        expect(g.price, g.title).not.toBe("");
        expect(g.duration, g.title).not.toBe("");
      }
    }
  });

  it("같은 곳은 한 번만 나온다(곳마다 카드 하나), 자세히 보기 주소도 겹치지 않는 영문 소문자", () => {
    const names = EXPERIENCE_PLACES.map((p) => p.name);
    expect(new Set(names).size).toBe(names.length);
    const slugs = EXPERIENCE_PLACES.map((p) => p.slug);
    expect(new Set(slugs).size).toBe(slugs.length);
    for (const s of slugs) expect(s).toMatch(/^[a-z-]+$/);
  });

  it("placeBySlug: 주소로 곳을 찾고, 없으면 null", () => {
    expect(placeBySlug(EXPERIENCE_PLACES, "gosori")?.name).toBe("제주고소리술익는집");
    expect(placeBySlug(EXPERIENCE_PLACES, "nowhere")).toBeNull();
  });

  it("곳의 대표 전화가 없으면 프로그램마다 전화가 있다", () => {
    for (const p of EXPERIENCE_PLACES.filter((x) => !x.contact)) {
      for (const g of p.programs) expect(g.contact, g.title).not.toBe("");
    }
  });

  it("홈페이지 · 인스타그램은 비었거나 https 주소", () => {
    for (const p of EXPERIENCE_PLACES) {
      if (p.homepage) expect(p.homepage, p.name).toMatch(/^https:\/\//);
      if (p.instagram) expect(p.instagram, p.name).toMatch(/^https:\/\/www\.instagram\.com\//);
    }
  });

  it("편의 정보가 있으면 다섯 칸이 모두 차 있다", () => {
    for (const p of EXPERIENCE_PLACES) {
      if (!p.amenities) continue;
      const a = p.amenities;
      expect(a.facilities.length, p.name).toBeGreaterThan(0);
      for (const v of [a.kids, a.sameDay, a.accessible, a.language]) expect(v, p.name).not.toBe("");
    }
  });

  it("장소 사진은 위키미디어 공용 CC 사진, 공식 사진은 official 폴더(git 제외) + 출처 이름과 원문 링크", () => {
    for (const p of EXPERIENCE_PLACES) {
      if (p.photo.kind === "place") {
        expect(p.photo.license, p.name).toMatch(/^CC/);
        expect(p.photo.page, p.name).toMatch(/^https:\/\/commons\.wikimedia\.org\//);
      }
      if (p.photo.kind === "official") {
        expect(p.photo.src, p.name).toMatch(/^\/images\/official\//);
        expect(p.photo.credit, p.name).not.toBe("");
        expect(p.photo.page, p.name).toMatch(/^https:\/\//);
      }
      if (p.photo.kind === "product") {
        expect(p.photo.src, p.name).toMatch(/^\/images\/products\/jeju-\d{3}\.png$/);
        expect(p.photo.page, p.name).toMatch(/^https:\/\/thesool\.com\//);
      }
    }
  });

  it("확인한 날은 YYYY-MM-DD", () => {
    expect(EXPERIENCES_CHECKED).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  });

  it("programCount: 프로그램 수를 모두 더한다", () => {
    expect(programCount(EXPERIENCE_PLACES)).toBe(8);
    expect(programCount([])).toBe(0);
  });
});

describe("EXPERIENCE_PLACES_EN", () => {
  const digits = (text: string) => text.replace(/[^0-9]/g, "");
  // 요금은 금액 밖의 숫자가 섞일 수 있어, 쉼표 있는 금액만 뽑아 견줍니다.
  const amounts = (text: string) => text.match(/\d{1,3}(,\d{3})+/g) ?? [];

  it("한국어판과 같은 순서 · 같은 사실(요금 · 시간 · 주소 숫자, 전화, 링크, 사진, 프로그램 수)", () => {
    expect(EXPERIENCE_PLACES_EN).toHaveLength(EXPERIENCE_PLACES.length);
    EXPERIENCE_PLACES.forEach((ko, i) => {
      const en = EXPERIENCE_PLACES_EN[i];
      expect(en.slug, ko.name).toBe(ko.slug);
      expect(en.contact, ko.name).toBe(ko.contact);
      expect(en.source, ko.name).toBe(ko.source);
      expect(en.homepage, ko.name).toBe(ko.homepage);
      expect(en.instagram, ko.name).toBe(ko.instagram);
      expect(digits(en.address), ko.name).toBe(digits(ko.address));
      expect({ ...en.photo, alt: "", credit: "", license: "" }, ko.name).toEqual({ ...ko.photo, alt: "", credit: "", license: "" });
      expect(en.kinds, ko.name).toHaveLength(ko.kinds.length);
      expect(Boolean(en.amenities), ko.name).toBe(Boolean(ko.amenities));
      expect(en.amenities?.facilities.length, ko.name).toBe(ko.amenities?.facilities.length);
      expect(en.programs, ko.name).toHaveLength(ko.programs.length);
      ko.programs.forEach((kp, j) => {
        const ep = en.programs[j];
        expect(amounts(ep.price), kp.title).toEqual(amounts(kp.price));
        expect(digits(ep.duration), kp.title).toBe(digits(kp.duration));
        expect(ep.contact, kp.title).toBe(kp.contact);
      });
    });
  });

  it("장소 사진의 저작자 · 라이선스는 바꾸지 않는다(CC 표기 조건)", () => {
    EXPERIENCE_PLACES.forEach((ko, i) => {
      if (ko.photo.kind !== "place") return;
      expect(EXPERIENCE_PLACES_EN[i].photo.credit).toBe(ko.photo.credit);
      expect(EXPERIENCE_PLACES_EN[i].photo.license).toBe(ko.photo.license);
    });
  });

  it("언어에 맞는 목록을 고른다", () => {
    expect(experiencesFor("ko")).toBe(EXPERIENCE_PLACES);
    expect(experiencesFor("en")).toBe(EXPERIENCE_PLACES_EN);
  });
});
