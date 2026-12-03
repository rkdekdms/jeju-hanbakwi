import { describe, expect, it } from "vitest";
import { parseRatings, rate, sortByMyRating } from "./ratings";
import type { Sool } from "./sool";

const sool = (id: string) => ({ id, name: id, kind: "약주" }) as Sool;

describe("parseRatings", () => {
  it("저장된 별점을 꺼내고, 1~5 정수가 아닌 값은 버린다", () => {
    expect(parseRatings('{"a":4,"b":0,"c":6,"d":2.5,"e":"5","f":1}')).toEqual({ a: 4, f: 1 });
  });
  it("비었거나 깨진 값 · 배열이면 빈 표", () => {
    expect(parseRatings(null)).toEqual({});
    expect(parseRatings("{깨짐")).toEqual({});
    expect(parseRatings("[1,2]")).toEqual({});
  });
});

describe("rate", () => {
  it("매기고 바꾸고, 같은 별을 다시 누르면 지운다(원래 표는 그대로)", () => {
    const r = { a: 3 };
    expect(rate(r, "b", 5)).toEqual({ a: 3, b: 5 });
    expect(rate(r, "a", 4)).toEqual({ a: 4 });
    expect(rate(r, "a", 3)).toEqual({});
    expect(rate(r, "a", 0)).toEqual({});
    expect(r).toEqual({ a: 3 });
  });
});

describe("sortByMyRating", () => {
  it("매긴 술만 별점 높은 순, 같은 별점은 원래 순서", () => {
    const list = [sool("a"), sool("b"), sool("c"), sool("d")];
    expect(sortByMyRating(list, { c: 5, a: 3, d: 5 }).map((s) => s.id)).toEqual(["c", "d", "a"]);
    expect(sortByMyRating(list, {})).toEqual([]);
  });
});
