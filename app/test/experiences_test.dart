// 경험하기 자료 모양(서버 GET /experiences → ExperiencePlace)과 순수 함수.
// 자료 자체의 검사(원문 링크 · 사진 출처 · 영어판)는 자료를 가진 서버 api/tests/test_experiences_data.py 에 있습니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/experiences.dart';

import 'support.dart';

void main() {
  test('서버 처음 자료를 그대로 읽는다: 4곳 · 체험 8가지 · 확인한 날', () async {
    final list = await FakeApi().getExperiences();
    expect(list.items.map((p) => p.slug), ['seongeup', 'gosori', 'gottbatt', 'saemju']);
    expect(programCount(list.items), 8);
    expect(list.checked, '2026-12-03');
    final gosori = list.items[1];
    expect(gosori.photo?.kind, 'official');
    expect(gosori.amenities?.facilities, isNotEmpty);
    expect(list.items.first.amenities, isNull);
  });

  test('관리자가 새로 넣은 곳: 사진 · 편의 정보 · 빈 칸이 없어도 읽는다', () {
    final p = ExperiencePlace.fromJson({
      'slug': 'new-place',
      'name': '새 곳',
      'photo': null,
      'amenities': null,
      'programs': [
        {'title': '막걸리 빚기'},
      ],
    });
    expect(p.photo, isNull);
    expect(p.checked, '');
    expect(p.programs.single.price, '');
  });

  test('telUri: 숫자만 남긴 전화 주소', () {
    expect(telUri('064-787-5046'), 'tel:0647875046');
  });
}
