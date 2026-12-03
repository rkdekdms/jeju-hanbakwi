import { describe, expect, it } from "vitest";
import { isApiKeyShape, isDeviceId, makeDeviceId, maskKey, quotaState } from "./aiKey";
import { aiHeaders } from "./api";

const quota = { free_total: 3, free_left: 2, own_key: false, key_error: false, limited: false };

describe("aiKey", () => {
  it("isApiKeyShape: 서버와 같은 모양(영문 · 숫자 · _ - 20~100자)만", () => {
    expect(isApiKeyShape("AIza" + "x".repeat(35))).toBe(true);
    expect(isApiKeyShape("  AIza" + "x".repeat(35) + " ")).toBe(true); // 앞뒤 빈칸은 봐줌
    expect(isApiKeyShape("짧은키")).toBe(false);
    expect(isApiKeyShape("AIza xxxxxxxxxxxxxxxxxxxxxxxx")).toBe(false);
  });

  it("isDeviceId · makeDeviceId: 만든 번호는 서버가 받는 모양", () => {
    expect(isDeviceId(makeDeviceId(() => "123e4567-e89b-12d3-a456-426614174000"))).toBe(true);
    expect(isDeviceId(null)).toBe(false);
    expect(isDeviceId("짧음")).toBe(false);
  });

  it("maskKey: 앞뒤 4자만 보여 준다", () => {
    expect(maskKey("AIzaSyABCDEFGHIJ1234")).toBe("AIza••••1234");
    expect(maskKey("abc")).toBe("••••");
  });

  it("quotaState: 틀린 키 > 내 키 > 다 씀 > IP 한도 > 무료 남음", () => {
    expect(quotaState(quota)).toBe("free");
    expect(quotaState({ ...quota, free_left: 0 })).toBe("used");
    expect(quotaState({ ...quota, limited: true })).toBe("limited");
    expect(quotaState({ ...quota, free_left: 0, own_key: true })).toBe("ownKey");
    expect(quotaState({ ...quota, own_key: true, key_error: true })).toBe("keyError");
  });

  it("aiHeaders: 있는 것만 헤더로(키는 주소에 넣지 않음)", () => {
    expect(aiHeaders({ deviceId: "device-0001", apiKey: null })).toEqual({ "X-Device-Id": "device-0001" });
    expect(aiHeaders({ deviceId: null, apiKey: "k" })).toEqual({ "X-Gemini-Key": "k" });
  });
});
