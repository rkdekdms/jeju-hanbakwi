import { describe, expect, it } from "vitest";
import { COCKTAILS, COCKTAILS_CHECKED, COCKTAILS_EN, cocktailsFor } from "./cocktails";

describe("COCKTAILS", () => {
  it("모든 레시피에 원문 링크 · 날짜 · 만든 곳 · 재료 · 순서가 있다(공개된 배합만 싣기 위해)", () => {
    for (const c of COCKTAILS) {
      expect(c.source.url, c.name).toMatch(/^https?:\/\//);
      expect(c.source.date, c.name).toMatch(/^\d{4}-\d{2}-\d{2}$/);
      expect(c.by, c.name).not.toBe("");
      expect(c.ingredients.length, c.name).toBeGreaterThan(0);
      expect(c.steps.length, c.name).toBeGreaterThan(0);
    }
  });

  it("바탕 술이 재료 첫 줄에 분량과 함께 있다", () => {
    for (const c of COCKTAILS) {
      expect(c.ingredients[0].name, c.name).toBe(c.base);
      expect(c.ingredients[0].amount, c.name).toMatch(/ml$/);
    }
  });

  it("확인한 날은 YYYY-MM-DD", () => {
    expect(COCKTAILS_CHECKED).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  });

  it("영어판은 같은 순서 · 같은 분량 · 같은 원문 링크", () => {
    expect(COCKTAILS_EN).toHaveLength(COCKTAILS.length);
    COCKTAILS.forEach((ko, i) => {
      const en = COCKTAILS_EN[i];
      expect(en.ingredients.map((x) => x.amount), ko.name).toEqual(ko.ingredients.map((x) => x.amount));
      expect(en.steps, ko.name).toHaveLength(ko.steps.length);
      expect(en.source.url, ko.name).toBe(ko.source.url);
      expect(en.source.date, ko.name).toBe(ko.source.date);
      expect(Boolean(en.glass), ko.name).toBe(Boolean(ko.glass));
    });
  });

  it("cocktailsFor: 언어에 맞는 목록", () => {
    expect(cocktailsFor("ko")).toBe(COCKTAILS);
    expect(cocktailsFor("en")).toBe(COCKTAILS_EN);
  });

  it("문구는 술을 권하지 않는다(과제 조건)", () => {
    const text = JSON.stringify(COCKTAILS);
    for (const word of ["마셔 보", "드셔 보", "즐겨 보", "추천합니다", "건배"]) expect(text).not.toContain(word);
  });
});
