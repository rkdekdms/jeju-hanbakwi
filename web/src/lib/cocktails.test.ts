import { describe, expect, it } from "vitest";
import { COCKTAILS, COCKTAILS_EN, cocktailFallbackPhoto, cocktailPhoto, cocktailsFor } from "./cocktails";

describe("COCKTAILS", () => {
  it("모든 칵테일에 바탕 술 id · 재료(비율 숫자 포함) · 만드는 법이 있다", () => {
    for (const c of COCKTAILS) {
      expect(c.soolId, c.name).toMatch(/^jeju-\d{3}$/);
      expect(c.ingredients.length, c.name).toBeGreaterThanOrEqual(2);
      expect(c.ingredients[0], c.name).toMatch(/\d/); // 첫 재료(바탕 술)에는 비율이 있다
      expect(c.method, c.name).not.toBe("");
    }
  });

  it("이름과 바탕 술은 겹치지 않는다", () => {
    expect(new Set(COCKTAILS.map((c) => c.name)).size).toBe(COCKTAILS.length);
    expect(new Set(COCKTAILS.map((c) => c.soolId)).size).toBe(COCKTAILS.length);
  });

  it("술을 권하는 말은 쓰지 않는다", () => {
    for (const c of [...COCKTAILS, ...COCKTAILS_EN]) {
      expect(`${c.method} ${c.tip}`).not.toMatch(/마셔 보세요|드셔 보세요|강추|must try/i);
    }
  });

  it("cocktailPhoto: 다듬은 누끼, 없으면 목록 상품 사진", () => {
    expect(cocktailPhoto(COCKTAILS[0])).toBe("/images/cocktails/jeju-030.png");
    expect(cocktailFallbackPhoto(COCKTAILS[0])).toBe("/images/products/jeju-030.png");
  });
});

describe("COCKTAILS_EN", () => {
  it("한국어판과 같은 순서 · 같은 바탕 술 · 같은 재료 수 · 같은 비율 숫자, 한글 없음", () => {
    expect(COCKTAILS_EN).toHaveLength(COCKTAILS.length);
    COCKTAILS.forEach((ko, i) => {
      const en = COCKTAILS_EN[i];
      expect(en.soolId, ko.name).toBe(ko.soolId);
      expect(en.style, ko.name).toBe(ko.style);
      expect(en.ingredients, ko.name).toHaveLength(ko.ingredients.length);
      const nums = (xs: string[]) => xs.join(" ").match(/\d+(\.\d+)?/g);
      expect(nums(en.ingredients), ko.name).toEqual(nums(ko.ingredients));
      const all = [en.name, en.soolName, en.method, en.tip, ...en.ingredients].join(" ");
      expect(all, ko.name).not.toMatch(/[가-힣]/);
    });
  });

  it("언어에 맞는 목록을 고른다", () => {
    expect(cocktailsFor("ko")).toBe(COCKTAILS);
    expect(cocktailsFor("en")).toBe(COCKTAILS_EN);
  });
});
