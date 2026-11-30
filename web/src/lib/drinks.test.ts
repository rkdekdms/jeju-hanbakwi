import { describe, expect, it } from "vitest";
import { DRINKS, INGREDIENTS, filterByIngredient, findDrink, levelToPercent } from "./drinks";

describe("levelToPercent", () => {
  it("1~3 단계를 막대 너비로 바꾼다", () => {
    expect(levelToPercent(1)).toBe(33);
    expect(levelToPercent(2)).toBe(67);
    expect(levelToPercent(3)).toBe(100);
  });

  it("범위를 벗어난 값은 1~3 안으로 맞춘다", () => {
    expect(levelToPercent(0)).toBe(33);
    expect(levelToPercent(9)).toBe(100);
  });
});

describe("filterByIngredient", () => {
  it("재료를 고르지 않으면 전부 돌려준다", () => {
    expect(filterByIngredient(DRINKS, null)).toHaveLength(DRINKS.length);
  });

  it("감귤을 고르면 감귤이 들어간 술만 남는다", () => {
    const names = filterByIngredient(DRINKS, "감귤").map((d) => d.name);
    expect(names).toEqual(["감귤 약주", "감귤 과실주"]);
  });

  it("맞는 술이 없으면 빈 목록", () => {
    expect(filterByIngredient([], "좁쌀")).toEqual([]);
  });
});

describe("findDrink", () => {
  it("id 로 찾고, 없으면 undefined", () => {
    expect(findDrink(DRINKS, "gosori")?.name).toBe("고소리술");
    expect(findDrink(DRINKS, "없는-술")).toBeUndefined();
  });
});

describe("임시 데이터", () => {
  it("id 가 겹치지 않는다", () => {
    const ids = DRINKS.map((d) => d.id);
    expect(new Set(ids).size).toBe(ids.length);
  });

  it("모든 재료 칩이 적어도 한 술에 쓰인다", () => {
    for (const ing of INGREDIENTS) {
      expect(filterByIngredient(DRINKS, ing).length).toBeGreaterThan(0);
    }
  });
});
