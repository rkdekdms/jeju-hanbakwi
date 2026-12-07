import { describe, expect, it } from "vitest";
import { EMPTY_FORM, formFromSool, parseForm, type SoolForm } from "./admin";
import type { Sool } from "./sool";

const filled: SoolForm = { ...EMPTY_FORM, name: " 한라 막걸리 ", kind: "탁주(저도)", brewery: "양조장" };

describe("parseForm", () => {
  it("빈 숫자칸은 null, 수상은 빈 줄을 빼고 한 줄에 하나", () => {
    const result = parseForm({ ...filled, abv: "6.5", volume_ml: "750", awards: "금상\n\n  은상 " });
    expect(result).toEqual({
      input: expect.objectContaining({ name: "한라 막걸리", abv: 6.5, volume_ml: 750, lat: null, awards: ["금상", "은상"] }),
    });
  });

  it("꼭 적을 칸 · 범위 · 모양이 틀리면 칸마다 까닭", () => {
    const result = parseForm({ ...EMPTY_FORM, abv: "120", volume_ml: "1.5", homepage: "www.x.com", phone: "전화" });
    expect("errors" in result && Object.keys(result.errors).sort()).toEqual(
      ["abv", "brewery", "homepage", "kind", "name", "phone", "volume_ml"].sort(),
    );
  });

  it("고칠 술을 입력칸으로 바꿨다가 다시 읽으면 같은 값", () => {
    const sool = {
      id: "jeju-001", name: "오메기술", kind: "약주", abv: 13, volume_ml: null, intro: "소개", feature: "",
      brewery: "양조장", address: "제주", homepage: "", phone: "064-1", awards: ["금상"], lat: 33.4, lng: 126.5,
    } as Sool;
    const result = parseForm(formFromSool(sool));
    expect("input" in result && result.input).toMatchObject({ name: "오메기술", abv: 13, volume_ml: null, awards: ["금상"], lat: 33.4 });
  });
});
