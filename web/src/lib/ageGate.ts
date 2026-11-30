// 탐라아라길 화면 입구의 나이 확인(만 19세 이상) 계산.
// 스스로 답하는 확인일 뿐 신분 인증이 아닙니다. 술을 파는 기능을 붙이려면 따로 성인 인증이 필요합니다.
// 저장소 읽기·쓰기는 hooks/useAgeGate.ts 가 하고, 여기는 화면 없이 테스트할 수 있는 계산만 둡니다.

/** 브라우저 저장소에 쓰는 이름 */
export const AGE_GATE_KEY = "tamra-age-confirmed-at";

/** "예" 라고 답한 뒤 다시 묻지 않는 시간: 하루 */
export const AGE_GATE_TTL_MS = 24 * 60 * 60 * 1000;

/**
 * 저장해 둔 "확인한 시각"이 아직 유효한지 봅니다.
 * 값이 없거나, 숫자가 아니거나, 미래 시각이거나, 하루가 지났으면 false(다시 묻기).
 */
export function isAgeConfirmed(stored: string | null, now: number): boolean {
  if (stored === null) return false;
  const at = Number(stored);
  if (!Number.isFinite(at) || at > now) return false;
  return now - at < AGE_GATE_TTL_MS;
}
