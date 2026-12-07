import { describe, expect, it } from "vitest";
import { experiencesPath } from "./api";
import { programCount, type ExperiencePlace } from "./experiences";

// 자료 자체(원문 링크 · 사진 출처 · 영어판)의 검사는 자료를 가진 서버 쪽 api/tests/test_experiences_data.py 에 있습니다.
const place = (slug: string, programs: number): ExperiencePlace => ({
  slug,
  name: slug,
  area: "",
  kinds: [],
  intro: "",
  address: "",
  contact: "",
  booking: "",
  homepage: "",
  instagram: "",
  source: "",
  checked: "2026-12-03",
  photo: null,
  programs: Array.from({ length: programs }, (_, i) => ({
    title: `p${i}`,
    what: "",
    duration: "",
    price: "",
    booking: "",
    contact: "",
  })),
  amenities: null,
});

describe("programCount", () => {
  it("프로그램 수를 모두 더한다", () => {
    expect(programCount([place("a", 2), place("b", 3)])).toBe(5);
    expect(programCount([])).toBe(0);
  });
});

describe("experiencesPath", () => {
  it("목록 · 한 곳 주소, 영어면 lang=en", () => {
    expect(experiencesPath(null, "ko")).toBe("/experiences");
    expect(experiencesPath(null, "en")).toBe("/experiences?lang=en");
    expect(experiencesPath("gosori", "en")).toBe("/experiences/gosori?lang=en");
  });

  it("주소에 들어가지 못할 글자는 바꾼다", () => {
    expect(experiencesPath("a/b", "ko")).toBe("/experiences/a%2Fb");
  });
});
