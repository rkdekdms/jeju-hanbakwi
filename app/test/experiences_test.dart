// web/src/lib/experiences.test.ts 와 같은 약속을 앱 데이터로 확인합니다(웹과 앱 데이터가 어긋나지 않게).
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/experiences.dart';
import 'package:jeju_hanbakwi/experiences_en.dart';

void main() {
  String digits(String text) => text.replaceAll(RegExp(r'[^0-9]'), '');
  // 요금은 금액 밖의 숫자가 섞일 수 있어, 쉼표 있는 금액만 뽑아 견줍니다.
  List<String> amounts(String text) => RegExp(r'\d{1,3}(,\d{3})+').allMatches(text).map((m) => m[0]!).toList();

  test('모든 곳에 원문 링크 · 체험 꼬리표 · 프로그램이 있고, 프로그램마다 요금 · 시간이 있다', () {
    for (final p in experiencePlaces) {
      expect(p.source, matches(RegExp(r'^https?://')), reason: p.name);
      expect(p.kinds, isNotEmpty, reason: p.name);
      expect(p.programs, isNotEmpty, reason: p.name);
      for (final g in p.programs) {
        expect(g.price, isNotEmpty, reason: g.title);
        expect(g.duration, isNotEmpty, reason: g.title);
      }
    }
  });

  test('같은 곳은 한 번만 나온다(곳마다 카드 하나)', () {
    final names = experiencePlaces.map((p) => p.name).toList();
    expect(names.toSet(), hasLength(names.length));
  });

  test('곳의 대표 전화가 없으면 프로그램마다 전화가 있다', () {
    for (final p in experiencePlaces.where((x) => x.contact.isEmpty)) {
      for (final g in p.programs) {
        expect(g.contact, isNotEmpty, reason: g.title);
      }
    }
  });

  test('홈페이지 · 인스타그램은 비었거나 https 주소', () {
    for (final p in experiencePlaces) {
      if (p.homepage.isNotEmpty) expect(p.homepage, startsWith('https://'), reason: p.name);
      if (p.instagram.isNotEmpty) expect(p.instagram, startsWith('https://www.instagram.com/'), reason: p.name);
    }
  });

  test('편의 정보가 있으면 다섯 칸이 모두 차 있다', () {
    for (final p in experiencePlaces.where((x) => x.amenities != null)) {
      final a = p.amenities!;
      expect(a.facilities, isNotEmpty, reason: p.name);
      for (final v in [a.kids, a.sameDay, a.accessible, a.language]) {
        expect(v, isNotEmpty, reason: p.name);
      }
    }
  });

  test('사진: 장소는 위키미디어 CC, 공식은 official 폴더 + 출처 이름 · 원문 링크, 상품은 더술닷컴', () {
    for (final p in experiencePlaces) {
      final photo = p.photo;
      switch (photo.kind) {
        case 'place':
          expect(photo.license, startsWith('CC'), reason: p.name);
          expect(photo.page, startsWith('https://commons.wikimedia.org/'), reason: p.name);
        case 'official':
          expect(photo.src, startsWith('/images/official/'), reason: p.name);
          expect(photo.credit, isNotEmpty, reason: p.name);
          expect(photo.page, startsWith('https://'), reason: p.name);
        case 'product':
          expect(photo.src, matches(RegExp(r'^/images/products/jeju-\d{3}\.png$')), reason: p.name);
          expect(photo.page, startsWith('https://thesool.com/'), reason: p.name);
        default:
          fail('모르는 사진 종류: ${photo.kind}');
      }
    }
  });

  test('확인한 날은 YYYY-MM-DD', () => expect(experiencesChecked, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$'))));

  test('programCount: 프로그램 수를 모두 더한다', () {
    expect(programCount(experiencePlaces), 8);
    expect(programCount(const []), 0);
  });

  test('영어 목록: 한국어와 같은 순서 · 같은 사실이고, 글에 한글이 없다', () {
    expect(experiencePlacesEn, hasLength(experiencePlaces.length));
    for (var i = 0; i < experiencePlaces.length; i++) {
      final ko = experiencePlaces[i], en = experiencePlacesEn[i];
      expect(en.contact, ko.contact, reason: ko.name);
      expect(en.source, ko.source, reason: ko.name);
      expect(en.homepage, ko.homepage, reason: ko.name);
      expect(en.instagram, ko.instagram, reason: ko.name);
      expect(digits(en.address), digits(ko.address), reason: ko.name);
      expect([en.photo.kind, en.photo.src, en.photo.page], [ko.photo.kind, ko.photo.src, ko.photo.page]);
      if (ko.photo.kind == 'place') {
        // CC 표기 조건이라 저작자 · 라이선스는 바꾸지 않습니다.
        expect([en.photo.credit, en.photo.license], [ko.photo.credit, ko.photo.license], reason: ko.name);
      }
      expect(en.kinds, hasLength(ko.kinds.length), reason: ko.name);
      expect(en.amenities == null, ko.amenities == null, reason: ko.name);
      expect(en.amenities?.facilities.length, ko.amenities?.facilities.length, reason: ko.name);
      expect(en.programs, hasLength(ko.programs.length), reason: ko.name);
      for (var j = 0; j < ko.programs.length; j++) {
        final kp = ko.programs[j], ep = en.programs[j];
        expect(amounts(ep.price), amounts(kp.price), reason: kp.title);
        expect(digits(ep.duration), digits(kp.duration), reason: kp.title);
        expect(ep.contact, kp.contact, reason: kp.title);
      }
      final a = en.amenities;
      final texts = [
        en.name,
        en.area,
        en.intro,
        en.address,
        en.booking,
        en.photo.alt,
        en.photo.credit,
        en.photo.license,
        ...en.kinds,
        for (final p in en.programs) ...[p.title, p.what, p.duration, p.price, p.booking],
        if (a != null) ...[...a.facilities, a.kids, a.sameDay, a.accessible, a.language],
      ];
      for (final text in texts) {
        expect(text, isNot(contains(RegExp(r'[가-힣]'))), reason: ko.name);
      }
    }
  });

  test('experiencesOf: 언어에 맞는 목록', () {
    expect(experiencesOf(AppLang.ko), same(experiencePlaces));
    expect(experiencesOf(AppLang.en), same(experiencePlacesEn));
  });

  test('telUri: 전화번호의 숫자만 남긴다', () => expect(telUri('010-6640-1559'), 'tel:01066401559'));
}
