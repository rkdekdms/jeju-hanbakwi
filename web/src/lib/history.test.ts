import { describe, expect, it } from "vitest";
import { JEJU_SOOL_HISTORY } from "./history";

describe("JEJU_SOOL_HISTORY", () => {
  it("모든 항목에 근거(출처 링크)가 하나 이상 있다", () => {
    for (const entry of JEJU_SOOL_HISTORY) {
      expect(entry.sources.length, entry.title).toBeGreaterThan(0);
      for (const s of entry.sources) expect(s.url, entry.title).toMatch(/^https:\/\//);
    }
  });

  it("연도가 적힌 항목은 오래된 것부터 차례로 놓인다", () => {
    const years = JEJU_SOOL_HISTORY.map((e) => Number(e.when)).filter((n) => !Number.isNaN(n));
    expect(years).toEqual([...years].sort((a, b) => a - b));
  });
});
