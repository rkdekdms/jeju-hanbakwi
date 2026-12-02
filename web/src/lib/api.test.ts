import { describe, expect, it } from "vitest";
import { ApiError, errorMessage, soolsPath } from "./api";
import { TAMRA, TAMRA_EN } from "./brand";

describe("soolsPath", () => {
  it("한국어면 예전 주소 그대로(lang 을 붙이지 않음)", () => {
    expect(soolsPath("/sools", {}, "ko")).toBe("/sools");
    expect(soolsPath("/sools/pairing", { food: "삼겹살" }, "ko")).toBe(`/sools/pairing?food=${encodeURIComponent("삼겹살")}`);
  });

  it("영어면 lang=en 을 붙인다", () => {
    expect(soolsPath("/sools", {}, "en")).toBe("/sools?lang=en");
    expect(soolsPath("/sools/taste", { strength: "light", taste: "sweet", scent: "any" }, "en")).toBe(
      "/sools/taste?strength=light&taste=sweet&scent=any&lang=en",
    );
  });

  it("영어여도 음식 이름은 받은 그대로(한국어) 보낸다", () => {
    const url = new URL(soolsPath("/sools/pairing", { food: "광어회" }, "en"), "http://x");
    expect(url.searchParams.get("food")).toBe("광어회");
    expect(url.searchParams.get("lang")).toBe("en");
  });
});

describe("errorMessage", () => {
  it("서버에 닿지 못하면 언어에 맞는 안내", () => {
    expect(errorMessage(new ApiError(0, "x"), "ko")).toBe(TAMRA.errorOffline);
    expect(errorMessage(new ApiError(0, "x"), "en")).toBe(TAMRA_EN.errorOffline);
  });

  it("서버 오류 글은 한국어뿐이라, 영어에서는 상태 번호로 만든 글", () => {
    expect(errorMessage(new ApiError(404, "술을 찾을 수 없어요"), "ko")).toBe("술을 찾을 수 없어요");
    expect(errorMessage(new ApiError(404, "술을 찾을 수 없어요"), "en")).toBe("Server error (404)");
  });

  it("모르는 오류", () => {
    expect(errorMessage(new Error("boom"))).toBe(TAMRA.errorUnknown);
    expect(errorMessage("boom", "en")).toBe(TAMRA_EN.errorUnknown);
  });
});
