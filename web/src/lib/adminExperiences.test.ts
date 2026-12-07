import { describe, expect, it } from "vitest";
import { EMPTY_EXPERIENCE_FORM, EMPTY_PROGRAM, formFromPlace, parseExperienceForm } from "./adminExperiences";
import type { ExperiencePlace } from "./experiences";

const place: ExperiencePlace = {
  slug: "gosori", name: "제주고소리술익는집", area: "서귀포시 표선면", kinds: ["누룩 만들기", "쉰다리 빚기"],
  intro: "", address: "", contact: "064-787-5046", booking: "", homepage: "https://x.com", instagram: "",
  source: "https://y.com", checked: "2026-12-03", photo: null, amenities: null,
  programs: [{ title: "누룩 만들기", what: "", duration: "1시간", price: "40,000원", booking: "", contact: "" }],
};

describe("parseExperienceForm", () => {
  it("새 곳: 빈 줄 · 빈 프로그램을 버리고 slug 를 함께 보낸다", () => {
    const r = parseExperienceForm(
      {
        ...EMPTY_EXPERIENCE_FORM,
        slug: "hallim-brewery",
        name: " 한림 양조 ",
        kinds: "막걸리 빚기\n\n ",
        programs: [{ ...EMPTY_PROGRAM, title: " 막걸리 빚기 ", price: "30,000원" }, EMPTY_PROGRAM],
      },
      true,
    );
    expect("input" in r && r.input).toMatchObject({
      slug: "hallim-brewery",
      name: "한림 양조",
      kinds: ["막걸리 빚기"],
      programs: [{ title: "막걸리 빚기", price: "30,000원" }],
    });
  });

  it("칸마다 까닭: slug · 이름 · 링크 · 전화 · 날짜 · 프로그램", () => {
    const r = parseExperienceForm(
      {
        ...EMPTY_EXPERIENCE_FORM,
        slug: "Bad Slug",
        homepage: "www.x",
        contact: "전화",
        checked: "2026/12/07",
        programs: [{ ...EMPTY_PROGRAM, price: "1원", contact: "x" }],
      },
      true,
    );
    expect("errors" in r && Object.keys(r.errors).sort()).toEqual(
      ["checked", "contact", "homepage", "name", "programs.0.contact", "programs.0.title", "slug"].sort(),
    );
  });

  it("프로그램 오류 번호는 화면의 칸 묶음 차례(앞의 빈 묶음을 세어서)", () => {
    const r = parseExperienceForm(
      { ...EMPTY_EXPERIENCE_FORM, name: "곳", programs: [EMPTY_PROGRAM, { ...EMPTY_PROGRAM, price: "1원" }] },
      false,
    );
    expect("errors" in r && Object.keys(r.errors)).toEqual(["programs.1.title"]);
  });

  it("프로그램이 하나도 없으면 안내", () => {
    const r = parseExperienceForm({ ...EMPTY_EXPERIENCE_FORM, name: "곳", programs: [EMPTY_PROGRAM] }, false);
    expect("errors" in r && r.errors.programs).toBeTruthy();
  });

  it("고치기: 입력칸으로 바꿨다가 다시 읽으면 같은 값, slug 는 보내지 않는다(주소는 바꾸지 않음)", () => {
    const r = parseExperienceForm(formFromPlace(place), false);
    expect("input" in r).toBe(true);
    if (!("input" in r)) return;
    expect(r.input.slug).toBeUndefined();
    expect(r.input.kinds).toEqual(place.kinds);
    expect(r.input.programs).toEqual(place.programs);
    expect(r.input.checked).toBe("2026-12-03");
  });
});
