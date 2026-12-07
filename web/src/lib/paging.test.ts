import { describe, expect, it } from "vitest";
import { appendPage, PAGE_MAX, PAGE_SIZE, reloadLimit } from "./paging";

describe("appendPage", () => {
  const key = (item: { id: string }) => item.id;

  it("다음 쪽을 뒤에 붙인다", () => {
    expect(appendPage([{ id: "a" }], [{ id: "b" }, { id: "c" }], key).map(key)).toEqual(["a", "b", "c"]);
  });

  it("이미 있는 줄은 두 번 넣지 않는다", () => {
    expect(appendPage([{ id: "a" }, { id: "b" }], [{ id: "b" }, { id: "c" }], key).map(key)).toEqual(["a", "b", "c"]);
  });
});

describe("reloadLimit", () => {
  it("보고 있던 만큼, 20~100 사이로", () => {
    expect(reloadLimit(0)).toBe(PAGE_SIZE);
    expect(reloadLimit(45)).toBe(45);
    expect(reloadLimit(300)).toBe(PAGE_MAX);
  });
});
