import { describe, expect, it } from "vitest";
import { AGE_GATE_TTL_MS, isAgeConfirmed } from "./ageGate";

const NOW = 1_800_000_000_000;

describe("isAgeConfirmed", () => {
  it("저장된 값이 없으면 다시 묻는다", () => {
    expect(isAgeConfirmed(null, NOW)).toBe(false);
  });

  it("하루 안에 확인했으면 묻지 않는다", () => {
    expect(isAgeConfirmed(String(NOW - 1000), NOW)).toBe(true);
  });

  it("하루가 지나면 다시 묻는다", () => {
    expect(isAgeConfirmed(String(NOW - AGE_GATE_TTL_MS), NOW)).toBe(false);
  });

  it("숫자가 아니거나 미래 시각이면 다시 묻는다", () => {
    expect(isAgeConfirmed("yes", NOW)).toBe(false);
    expect(isAgeConfirmed(String(NOW + 60_000), NOW)).toBe(false);
  });
});
