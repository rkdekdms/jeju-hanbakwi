import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/roulette.dart';

void main() {
  test('pickIndex: 범위 안의 번호, 빈 목록이면 -1', () {
    expect(pickIndex(0, Random(1)), -1);
    for (var i = 0; i < 100; i++) {
      expect(pickIndex(5, Random(i)), inInclusiveRange(0, 4));
    }
  });

  test('nextTurns: 늘 앞으로, 최소 다섯 바퀴 이상 돈다', () {
    for (var seed = 0; seed < 50; seed++) {
      final t = nextTurns(2, Random(seed));
      expect(t, greaterThanOrEqualTo(7));
      expect(t, lessThan(8));
    }
  });
}
