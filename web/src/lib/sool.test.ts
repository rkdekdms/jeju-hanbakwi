import { describe, expect, it } from "vitest";
import { SOOLS, SOOL_GROUPS, cityOf, filterByGroup, formatSpec, groupOf, photoOf } from "./sool";

describe("groupOf", () => {
  it("원본 주종을 큰 갈래로 묶는다", () => {
    expect(groupOf("탁주(고도)")).toBe("탁주");
    expect(groupOf("탁주(저도)")).toBe("탁주");
    expect(groupOf("증류주")).toBe("증류주");
  });

  it("모르는 주종은 null", () => {
    expect(groupOf("맥주")).toBeNull();
  });
});

describe("filterByGroup", () => {
  it("고르지 않으면 전부", () => {
    expect(filterByGroup(SOOLS, null)).toHaveLength(SOOLS.length);
  });

  it("탁주를 고르면 탁주만 남는다", () => {
    const kinds = filterByGroup(SOOLS, "탁주").map((s) => s.kind);
    expect(kinds.length).toBeGreaterThan(0);
    expect(kinds.every((k) => k.startsWith("탁주"))).toBe(true);
  });
});

describe("formatSpec", () => {
  it("도수와 용량을 잇는다", () => {
    expect(formatSpec(40, 500)).toBe("40도 · 500ml");
  });

  it("없는 값은 뺀다", () => {
    expect(formatSpec(40, null)).toBe("40도");
    expect(formatSpec(null, null)).toBe("");
  });
});

describe("cityOf", () => {
  it("주소 쓰는 법이 달라도 시를 찾는다", () => {
    expect(cityOf("제주특별자치도 서귀포시 남원읍 신례천로46")).toBe("서귀포시");
    expect(cityOf("제주 제주시 구좌읍 종달로5길 27")).toBe("제주시");
    expect(cityOf("제주도 어딘가")).toBe("");
  });
});

describe("공공데이터 20개", () => {
  it("20개이고 id 가 겹치지 않는다", () => {
    expect(SOOLS).toHaveLength(20);
    expect(new Set(SOOLS.map((s) => s.id)).size).toBe(20);
  });

  it("모든 술이 다섯 갈래 중 하나에 들고, 갈래마다 한 개 이상 있다", () => {
    for (const s of SOOLS) expect(groupOf(s.kind)).not.toBeNull();
    for (const g of SOOL_GROUPS) expect(filterByGroup(SOOLS, g).length).toBeGreaterThan(0);
  });

  it("모든 술이 제주시나 서귀포시 양조장이다", () => {
    for (const s of SOOLS) expect(cityOf(s.address)).not.toBe("");
  });

  it("모든 술에 사진과 출처가 있다", () => {
    for (const s of SOOLS) {
      const p = photoOf(s);
      expect(p.src).toMatch(/^\/images\/sool\//);
      expect(p.page).toMatch(/^https:\/\/commons\.wikimedia\.org\//);
    }
  });
});
