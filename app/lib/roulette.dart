import 'dart:math';

/// 룰렛: 술 목록에서 한 가지를 뽑고, 바퀴를 얼마나 돌릴지 정하는 계산. 화면 없이 테스트하려고 순수 함수로 뺐습니다(웹 lib/roulette.ts 와 같은 규칙).
/// 어느 술이 뽑히는지는 바퀴 그림과 상관없이 pickIndex 가 정하고, 바퀴는 "돌았다 멈추는 느낌"만 냅니다.

/// 바퀴가 도는 시간. 화면의 애니메이션 시간과 결과를 보여 주는 때를 맞추는 값입니다.
const spinDuration = Duration(milliseconds: 4000);

/// 0 이상 count 미만의 번호 하나. 빈 목록이면 -1.
int pickIndex(int count, Random rng) => count <= 0 ? -1 : rng.nextInt(count);

/// 이번에 멈출 바퀴 수(turns). 지금 값에서 최소 다섯 바퀴 + 알 수 없는 만큼 더 돕니다(늘 앞으로만 돌게).
double nextTurns(double current, Random rng) => current + 5 + rng.nextDouble();
