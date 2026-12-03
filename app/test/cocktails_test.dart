// web/src/lib/cocktails.test.ts 와 같은 약속을 앱 데이터로 확인합니다(웹과 앱 데이터가 어긋나지 않게).
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/cocktails.dart';

void main() {
  test('모든 레시피에 원문 링크 · 날짜 · 만든 곳 · 재료 · 순서가 있다', () {
    for (final c in cocktails) {
      expect(c.source.url, startsWith('http'), reason: c.name);
      expect(c.source.date, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')), reason: c.name);
      expect(c.by, isNotEmpty, reason: c.name);
      expect(c.ingredients, isNotEmpty, reason: c.name);
      expect(c.steps, isNotEmpty, reason: c.name);
    }
  });

  test('바탕 술이 재료 첫 줄에 분량과 함께 있다', () {
    for (final c in cocktails) {
      expect(c.ingredients.first.$1, c.base, reason: c.name);
      expect(c.ingredients.first.$2, endsWith('ml'), reason: c.name);
    }
  });

  test('확인한 날은 YYYY-MM-DD', () => expect(cocktailsChecked, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$'))));

  test('영어판은 같은 순서 · 같은 분량 · 같은 원문 링크', () {
    expect(cocktailsEn, hasLength(cocktails.length));
    for (var i = 0; i < cocktails.length; i++) {
      final ko = cocktails[i], en = cocktailsEn[i];
      expect([for (final x in en.ingredients) x.$2], [for (final x in ko.ingredients) x.$2], reason: ko.name);
      expect(en.steps, hasLength(ko.steps.length), reason: ko.name);
      expect(en.source.url, ko.source.url, reason: ko.name);
      expect(en.glass.isEmpty, ko.glass.isEmpty, reason: ko.name);
    }
  });

  test('cocktailsOf: 언어에 맞는 목록', () {
    expect(cocktailsOf(AppLang.ko), same(cocktails));
    expect(cocktailsOf(AppLang.en), same(cocktailsEn));
  });

  test('웹과 같은 이름 · 원문(웹 cocktails.ts 와 짝)', () {
    expect([for (final c in cocktails) c.name], ['고소리술 네그로니 하이볼', '제주 슬링', '제주 마가리타']);
  });
}
