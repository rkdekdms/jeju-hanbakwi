// web/src/lib/experiences.test.ts 와 같은 약속을 앱 데이터로 확인합니다(웹과 앱 데이터가 어긋나지 않게).
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/experiences.dart';

void main() {
  test('모든 체험에 원문 링크 · 요금 · 문의처가 있다(실제 정보만 싣기 위해)', () {
    for (final e in experiences) {
      expect(e.source, matches(RegExp(r'^https?://')), reason: e.title);
      expect(e.price, isNotEmpty, reason: e.title);
      expect(e.contact, isNotEmpty, reason: e.title);
    }
  });

  test('장소 사진은 위키미디어 공용 CC 사진이고 저작자 · 라이선스 · 원본 링크가 있다', () {
    final places = experiences.where((e) => e.photo.kind == 'place').toList();
    expect(places, isNotEmpty);
    for (final e in places) {
      expect(e.photo.src, matches(RegExp(r'^/images/(visit|sool)/')), reason: e.title);
      expect(e.photo.credit, isNotEmpty, reason: e.title);
      expect(e.photo.license, startsWith('CC'), reason: e.title);
      expect(e.photo.page, startsWith('https://commons.wikimedia.org/'), reason: e.title);
    }
  });

  test("공식 사진은 official 폴더에 있고 업체 공식 페이지 링크 · '공식 홈페이지' 출처가 있다", () {
    for (final e in experiences.where((x) => x.photo.kind == 'official')) {
      expect(e.photo.src, startsWith('/images/official/'), reason: e.title);
      expect(e.photo.credit, contains('공식 홈페이지'), reason: e.title);
      expect(e.photo.page, e.source, reason: e.title);
    }
  });

  test('확인한 날은 YYYY-MM-DD', () => expect(experiencesChecked, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$'))));

  test('placesOf: 운영하는 곳을 겹치지 않게, 처음 나온 순서로', () {
    expect(placesOf(experiences), ['성읍민속마을 체험공방', '제주곶밭', '제주샘주']);
  });

  test('telUri: 전화번호의 숫자만 남긴다', () => expect(telUri('010-6640-1559'), 'tel:01066401559'));
}
