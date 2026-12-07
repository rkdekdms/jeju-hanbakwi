// 룰렛: 술 목록에서 한 가지를 뽑는 계산. 화면 없이 테스트하려고 순수 함수로 뺐습니다.
// 돌아가는 모습은 "이름이 바뀌는 순서(frames)"와 "각 칸에 머무는 시간(delays)"으로만 정하고, 마지막 칸이 뽑힌 술입니다.

const STEPS = 16; // 몇 칸을 지나서 멈출지

/** 0 이상 count 미만의 번호 하나. rng 를 바꿔 끼우면 테스트에서 결과를 정할 수 있습니다. */
export function pickIndex(count: number, rng: () => number = Math.random): number {
  if (count <= 0) return -1;
  return Math.min(count - 1, Math.floor(rng() * count));
}

/** 이름이 바뀌는 순서. 같은 술이 연달아 나오지 않고(1개뿐이면 예외), 마지막이 뽑힌 술입니다. */
export function spinFrames(count: number, rng: () => number = Math.random): number[] {
  if (count <= 0) return [];
  const final = pickIndex(count, rng);
  if (count === 1) return [0];
  // 뒤에서부터 채웁니다: 마지막은 뽑힌 술, 그 앞 칸들은 바로 뒤 칸과 다른 술을 고릅니다(연달아 같은 술 방지).
  const frames: number[] = [final];
  for (let i = 0; i < STEPS - 1; i++) {
    const after = frames[0];
    // after 를 뺀 (count - 1)개 중에서 고르려고 한 칸 건너뜁니다.
    const r = pickIndex(count - 1, rng);
    frames.unshift(r >= after ? r + 1 : r);
  }
  return frames;
}

/** 각 칸에 머무는 시간(ms). 처음엔 빠르게, 끝으로 갈수록 느려져 "멈추는 느낌"을 냅니다. */
export function spinDelay(step: number): number {
  return Math.round(60 * 1.13 ** step);
}
