// 룰렛: 술 목록에서 한 가지를 뽑고, 바퀴를 얼마나 돌릴지 정하는 계산. 화면 없이 테스트하려고 순수 함수로 뺐습니다.
// 어느 술이 뽑히는지는 바퀴 그림과 상관없이 pickIndex 가 정하고, 바퀴는 "돌았다 멈추는 느낌"만 냅니다.

/** 바퀴가 도는 시간(ms). 화면의 transition 시간과 결과를 보여 주는 때를 맞추는 값입니다. */
export const SPIN_MS = 4000;

/** 0 이상 count 미만의 번호 하나. rng 를 바꿔 끼우면 테스트에서 결과를 정할 수 있습니다. 빈 목록이면 -1. */
export function pickIndex(count: number, rng: () => number = Math.random): number {
  if (count <= 0) return -1;
  return Math.min(count - 1, Math.floor(rng() * count));
}

/** 이번에 멈출 각도(도). 지금 각도에서 최소 다섯 바퀴 + 알 수 없는 만큼 더 돕니다(늘 앞으로만 돌게). */
export function nextAngle(current: number, rng: () => number = Math.random): number {
  return current + 360 * 5 + Math.floor(rng() * 360);
}
