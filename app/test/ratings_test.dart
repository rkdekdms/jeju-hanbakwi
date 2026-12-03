// web/src/lib/ratings.test.ts 와 같은 약속을 앱에서 확인합니다 + 컨트롤러 · 지도 상태의 "내 별점 높은 순".
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:jeju_hanbakwi/controllers/language_controller.dart';
import 'package:jeju_hanbakwi/controllers/ratings_controller.dart';
import 'package:jeju_hanbakwi/controllers/sools_controller.dart';
import 'package:jeju_hanbakwi/ratings.dart';

import 'support.dart';

void main() {
  test('parseRatings: 1~5 정수만 남기고, 비었거나 깨진 값 · 배열이면 빈 표', () {
    expect(parseRatings('{"a":4,"b":0,"c":6,"d":2.5,"e":"5","f":1}'), {'a': 4, 'f': 1});
    expect(parseRatings(null), isEmpty);
    expect(parseRatings('{깨짐'), isEmpty);
    expect(parseRatings('[1,2]'), isEmpty);
    expect(parseRatings(encodeRatings({'x': 3})), {'x': 3});
  });

  test('rate: 매기고 바꾸고, 같은 별을 다시 누르면 지운다(원래 표는 그대로)', () {
    final r = {'a': 3};
    expect(rate(r, 'b', 5), {'a': 3, 'b': 5});
    expect(rate(r, 'a', 4), {'a': 4});
    expect(rate(r, 'a', 3), isEmpty);
    expect(rate(r, 'a', 0), isEmpty);
    expect(r, {'a': 3});
  });

  test('sortByMyRating: 매긴 술만 별점 높은 순, 같은 별점은 원래 순서', () {
    final list = [sool('a', '약주'), sool('b', '약주'), sool('c', '약주'), sool('d', '약주')];
    expect(sortByMyRating(list, {'c': 5, 'a': 3, 'd': 5}).map((s) => s.id), ['c', 'd', 'a']);
    expect(sortByMyRating(list, {}), isEmpty);
  });

  test('RatingsController: 매긴 별점이 저장소에 남고 다시 불러온다', () async {
    final storage = MemoryRatingStorage();
    final c = RatingsController(storage);
    await c.load();
    await c.setRating('jeju-001', 4);
    expect(c.of('jeju-001'), 4);
    expect(c.of('jeju-002'), 0);
    final again = RatingsController(storage);
    await again.load();
    expect(again.ratings, {'jeju-001': 4});
    await again.setRating('jeju-001', 4);
    expect(parseRatings(await storage.read()), isEmpty);
  });

  test('SoolsController: "내 별점 높은 순"을 고르면 매긴 술만 높은 순, 별점이 바뀌면 바로 따라간다', () async {
    final ratings = RatingsController(MemoryRatingStorage('{"jeju-001":3,"jeju-002":5}'));
    await ratings.load();
    final c = SoolsController(
      FakeApi(),
      FavoritesController(MemoryFavoriteStorage()),
      LanguageController(MemoryLanguageStorage(AppLang.ko)),
      ratings,
    );
    await c.load();
    expect(c.ratedSools.map((s) => s.id), ['jeju-002', 'jeju-001']);
    c.chooseRated();
    expect(c.shown.map((s) => s.id), ['jeju-002', 'jeju-001']);
    await ratings.setRating('jeju-002', 5); // 같은 별 → 지움
    expect(c.shown.map((s) => s.id), ['jeju-001']);
    c.chooseGroup(null);
    expect(c.onlyRated, isFalse);
  });
}
