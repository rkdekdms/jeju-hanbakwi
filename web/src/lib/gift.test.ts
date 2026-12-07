import { describe, expect, it } from "vitest";
import { composeWish, MAX_WISH_LENGTH } from "./gift";

describe("composeWish", () => {
  it("세 칸을 한 줄로 합친다", () => {
    expect(composeWish({ who: "부모님 환갑", budget: "5만 원대", taste: "순한 걸로" })).toBe("부모님 환갑, 예산 5만 원대, 순한 걸로");
  });
  it("빈 칸은 뺀다", () => {
    expect(composeWish({ who: "친구", budget: " ", taste: "" })).toBe("친구");
  });
  it("받는 사람이 비면 빈 글", () => {
    expect(composeWish({ who: "  ", budget: "3만 원", taste: "달콤한" })).toBe("");
  });
  it("여러 빈칸은 하나로, 80자까지", () => {
    expect(composeWish({ who: "a   b", budget: "", taste: "" })).toBe("a b");
    expect(composeWish({ who: "가".repeat(200), budget: "", taste: "" })).toHaveLength(MAX_WISH_LENGTH);
  });
});
