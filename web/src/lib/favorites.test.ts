import { describe, expect, it } from "vitest";
import { filterByIds, parseFavorites, toggleFavorite } from "./favorites";
import type { Sool } from "./sool";

const sool = (id: string) => ({ id, name: id, kind: "약주" }) as Sool;

describe("parseFavorites", () => {
  it("저장된 id 목록을 꺼내고 겹친 것은 하나로", () => {
    expect(parseFavorites('["jeju-002","jeju-003","jeju-002"]')).toEqual(["jeju-002", "jeju-003"]);
  });
  it("비었거나 깨진 값이면 빈 목록", () => {
    expect(parseFavorites(null)).toEqual([]);
    expect(parseFavorites("{깨짐")).toEqual([]);
    expect(parseFavorites('{"a":1}')).toEqual([]);
    expect(parseFavorites('["a", 3, null]')).toEqual(["a"]);
  });
});

describe("toggleFavorite", () => {
  it("없으면 넣고, 있으면 뺀다(원래 목록은 그대로)", () => {
    const ids = ["a"];
    expect(toggleFavorite(ids, "b")).toEqual(["a", "b"]);
    expect(toggleFavorite(ids, "a")).toEqual([]);
    expect(ids).toEqual(["a"]);
  });
});

describe("filterByIds", () => {
  it("즐겨찾기한 술만 목록 순서대로", () => {
    const list = [sool("a"), sool("b"), sool("c")];
    expect(filterByIds(list, ["c", "a"]).map((s) => s.id)).toEqual(["a", "c"]);
    expect(filterByIds(list, [])).toEqual([]);
  });
});
