// web/src/lib/cocktails.test.ts 와 같은 약속을 앱 데이터로 확인합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/cocktails.dart';
import 'package:jeju_hanbakwi/cocktails_en.dart';

void main() {
  List<String> nums(List<String> xs) => RegExp(r'\d+(\.\d+)?').allMatches(xs.join(' ')).map((m) => m[0]!).toList();

  test('모든 칵테일에 바탕 술 id · 재료(첫 재료에 비율) · 만드는 법이 있다', () {
    for (final c in cocktails) {
      expect(c.soolId, matches(RegExp(r'^jeju-\d{3}$')), reason: c.name);
      expect(c.ingredients.length, greaterThanOrEqualTo(2), reason: c.name);
      expect(c.ingredients.first, matches(RegExp(r'\d')), reason: c.name);
      expect(c.method, isNotEmpty, reason: c.name);
    }
  });

  test('이름과 바탕 술은 겹치지 않는다', () {
    expect(cocktails.map((c) => c.name).toSet(), hasLength(cocktails.length));
    expect(cocktails.map((c) => c.soolId).toSet(), hasLength(cocktails.length));
  });

  test('영어판: 같은 순서 · 같은 바탕 술 · 같은 비율 숫자, 한글 없음', () {
    expect(cocktailsEn, hasLength(cocktails.length));
    for (var i = 0; i < cocktails.length; i++) {
      final ko = cocktails[i], en = cocktailsEn[i];
      expect(en.soolId, ko.soolId, reason: ko.name);
      expect(en.style, ko.style, reason: ko.name);
      expect(en.ingredients, hasLength(ko.ingredients.length), reason: ko.name);
      expect(nums(en.ingredients), nums(ko.ingredients), reason: ko.name);
      final all = [en.name, en.soolName, en.method, en.tip, ...en.ingredients].join(' ');
      expect(all, isNot(contains(RegExp(r'[가-힣]'))), reason: ko.name);
    }
  });

  test('cocktailsOf · cocktailPhoto', () {
    expect(cocktailsOf(AppLang.ko), same(cocktails));
    expect(cocktailsOf(AppLang.en), same(cocktailsEn));
    expect(cocktailPhoto(cocktails.first), '/images/cocktails/jeju-030.png');
    expect(cocktailFallbackPhoto(cocktails.first), '/images/products/jeju-030.png');
  });
}
