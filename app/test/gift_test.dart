import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/gift.dart';

void main() {
  test('세 칸을 한 줄로 합친다', () {
    expect(composeWish('부모님 환갑', '5만 원대', '순한 걸로'), '부모님 환갑, 예산 5만 원대, 순한 걸로');
  });
  test('빈 칸은 뺀다', () => expect(composeWish('친구', ' ', ''), '친구'));
  test('받는 사람이 비면 빈 글', () => expect(composeWish('  ', '3만 원', '달콤한'), ''));
  test('여러 빈칸은 하나로, 80자까지', () {
    expect(composeWish('a   b', '', ''), 'a b');
    expect(composeWish('가' * 200, '', '').length, maxWishLength);
    expect(normalizeWish('  a   b  '), 'a b');
  });
}
