import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/roulette.dart';

void main() {
  test('pickIndex: 범위 안의 번호, 빈 목록이면 -1', () {
    expect(pickIndex(0, Random(1)), -1);
    for (var i = 0; i < 100; i++) {
      final v = pickIndex(5, Random(i));
      expect(v, inInclusiveRange(0, 4));
    }
  });

  test('spinFrames: 모두 범위 안이고 같은 술이 연달아 나오지 않는다', () {
    for (var n = 2; n <= 6; n++) {
      for (var seed = 0; seed < 50; seed++) {
        final f = spinFrames(n, Random(seed));
        expect(f.length, spinSteps);
        for (var i = 0; i < f.length; i++) {
          expect(f[i], inInclusiveRange(0, n - 1));
          if (i > 0) expect(f[i], isNot(f[i - 1]));
        }
      }
    }
  });

  test('술이 하나면 그 술만, 없으면 빈 목록', () {
    expect(spinFrames(1, Random(1)), [0]);
    expect(spinFrames(0, Random(1)), isEmpty);
  });

  test('spinDelay: 점점 길어진다', () {
    expect(spinDelay(15), greaterThan(spinDelay(0)));
  });
}
