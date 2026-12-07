import 'dart:math';

/// 룰렛(술병 뽑기): 술 목록에서 한 가지를 뽑는 계산. 화면 없이 테스트하려고 순수 함수로 뺐습니다(웹 lib/roulette.ts 와 같은 규칙).
/// 돌아가는 모습은 "이름이 바뀌는 순서(spinFrames)"와 "각 칸에 머무는 시간(spinDelay)"으로만 정하고, 마지막 칸이 뽑힌 술입니다.
const spinSteps = 16; // 몇 칸을 지나서 멈출지

/// 0 이상 count 미만의 번호 하나. 빈 목록이면 -1.
int pickIndex(int count, Random rng) => count <= 0 ? -1 : rng.nextInt(count);

/// 이름이 바뀌는 순서. 같은 술이 연달아 나오지 않고(1개뿐이면 예외), 마지막이 뽑힌 술입니다.
List<int> spinFrames(int count, Random rng) {
  if (count <= 0) return [];
  if (count == 1) return [0];
  // 뒤에서부터 채웁니다: 마지막은 뽑힌 술, 그 앞 칸들은 바로 뒤 칸과 다른 술을 고릅니다.
  final frames = <int>[pickIndex(count, rng)];
  for (var i = 0; i < spinSteps - 1; i++) {
    final after = frames.first;
    final r = rng.nextInt(
      count - 1,
    ); // after 를 뺀 (count - 1)개 중에서 고르려고 한 칸 건너뜁니다
    frames.insert(0, r >= after ? r + 1 : r);
  }
  return frames;
}

/// 각 칸에 머무는 시간. 처음엔 빠르게, 끝으로 갈수록 느려져 "멈추는 느낌"을 냅니다.
Duration spinDelay(int step) =>
    Duration(milliseconds: (60 * pow(1.13, step)).round());
