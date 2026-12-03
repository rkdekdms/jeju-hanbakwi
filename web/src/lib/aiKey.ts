// AI 음식 추천 횟수 · 내 API 키(순수 함수). 저장은 hooks/useAiKey.ts 가 이 브라우저(localStorage)에 합니다.
// 규칙은 서버가 정합니다(docs/api.md "AI 사용 횟수"): 기기마다 무료 3번, 그 뒤에는 자기 키를 넣어야 AI 추천.
import type { AiQuota } from "./sool";

/** 이 브라우저의 기기 번호를 저장하는 이름. 무료 횟수를 기기마다 세는 데 씁니다. */
export const DEVICE_KEY = "tamra-device-id";
/** 사용자가 넣은 Gemini API 키를 저장하는 이름. 이 브라우저에만 있고, 추천할 때만 우리 서버로 보냅니다. */
export const AI_KEY_KEY = "tamra-gemini-key";
/** 키를 만드는 곳(구글 AI Studio) */
export const AI_KEY_HELP_URL = "https://aistudio.google.com/apikey";

/** 서버(services/ai_quota.py)와 같은 모양 검사. 틀린 모양은 저장하지 않습니다. */
export function isApiKeyShape(key: string): boolean {
  return /^[A-Za-z0-9_-]{20,100}$/.test(key.trim());
}

/** 서버가 받는 기기 번호 모양(영문 · 숫자 · - 8~64자) */
export function isDeviceId(id: string | null): id is string {
  return !!id && /^[A-Za-z0-9-]{8,64}$/.test(id);
}

/** 새 기기 번호. 브라우저가 주는 무작위 번호(UUID)를 씁니다. */
export function makeDeviceId(random: () => string = () => crypto.randomUUID()): string {
  return random();
}

/** 화면에 보여 줄 키: 앞 4자와 뒤 4자만(어깨 너머로 보여도 괜찮게). */
export function maskKey(key: string): string {
  return key.length <= 8 ? "••••" : `${key.slice(0, 4)}••••${key.slice(-4)}`;
}

/**
 * 결과 아래 안내의 종류. 화면은 이 값으로 문구와 키 입력칸을 고릅니다.
 * - ownKey: 내 키로 AI 추천 중 · keyError: 내 키가 틀림 · free: 무료가 남음 · used: 무료를 다 씀 · limited: 오늘 IP 한도
 */
export type QuotaState = "ownKey" | "keyError" | "free" | "used" | "limited";

export function quotaState(quota: AiQuota): QuotaState {
  if (quota.key_error) return "keyError";
  if (quota.own_key) return "ownKey";
  if (quota.free_left <= 0) return "used";
  if (quota.limited) return "limited";
  return "free";
}
