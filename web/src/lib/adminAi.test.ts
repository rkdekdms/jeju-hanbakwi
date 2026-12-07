import { describe, expect, it } from "vitest";
import { applicable, fieldLines, opLabel, type AiAction } from "./adminAi";

const act = (error = ""): AiAction => ({ op: "sool_update", target: "jeju-001", label: "x", fields: {}, error });

describe("adminAi", () => {
  it("오류 없는 일만 반영 대상", () => {
    expect(applicable([act(), act("없는 술입니다."), act()])).toHaveLength(2);
  });
  it("바뀌는 칸을 줄로, 긴 글은 줄임", () => {
    const lines = fieldLines({ name: "고소리술", intro: "가".repeat(100), awards: ["a"] });
    expect(lines[0]).toBe("name: 고소리술");
    expect(lines[1].endsWith("…")).toBe(true);
    expect(lines[2]).toBe('awards: ["a"]');
  });
  it("일 이름", () => {
    expect(opLabel("place_hide")).toBe("체험 숨기기");
  });
});
