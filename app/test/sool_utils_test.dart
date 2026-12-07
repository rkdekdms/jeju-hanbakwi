// web/src/lib/sool.test.ts 와 같은 경우를 앱의 sool_utils.dart 로 시험합니다(웹과 앱이 같은 답을 내는지).
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/admin_experience_form.dart';
import 'package:jeju_hanbakwi/admin_form.dart';
import 'package:jeju_hanbakwi/experiences.dart';
import 'package:jeju_hanbakwi/models/sool.dart';
import 'package:jeju_hanbakwi/paging.dart';
import 'package:jeju_hanbakwi/sool_utils.dart';

import 'support.dart';

void main() {
  final sample = [
    sool('a', '탁주(고도)'),
    sool('b', '탁주(저도)'),
    sool('c', '약주'),
    sool('d', '증류주', address: '제주특별자치도 서귀포시'),
    sool('e', '과실주'),
    sool('f', '리큐르'),
  ];

  group('groupOf', () {
    test('원본 주종을 큰 갈래로 묶는다', () {
      expect(groupOf('탁주(고도)'), '탁주');
      expect(groupOf('탁주(저도)'), '탁주');
      expect(groupOf('증류주'), '증류주');
    });
    test('모르는 주종은 null', () => expect(groupOf('맥주'), isNull));
  });

  group('filterByGroup', () {
    test('고르지 않으면 전부', () => expect(filterByGroup(sample, null), hasLength(sample.length)));
    test('탁주를 고르면 고도 · 저도가 함께 남는다', () {
      expect(filterByGroup(sample, '탁주').map((s) => s.id), ['a', 'b']);
    });
    test('맞는 술이 없으면 빈 목록', () => expect(filterByGroup(const [], '약주'), isEmpty));
  });

  group('formatSpec', () {
    test('도수와 용량을 잇는다', () => expect(formatSpec(40, 500), '40도 · 500ml'));
    test('없는 값은 뺀다', () {
      expect(formatSpec(40, null), '40도');
      expect(formatSpec(null, null), '');
    });
    test('서버가 정수를 소수로 보내도 웹과 같은 글(25.0 → 25도, 6.5 → 6.5도)', () {
      expect(formatSpec(25.0, null), '25도');
      expect(formatSpec(6.5, null), '6.5도');
    });
  });

  test('cityOf: 주소 쓰는 법이 달라도 시를 찾는다', () {
    expect(cityOf('제주특별자치도 서귀포시 남원읍 신례천로46'), '서귀포시');
    expect(cityOf('제주 제주시 구좌읍 종달로5길 27'), '제주시');
    expect(cityOf('제주도 어딘가'), '');
  });

  test('filterByIds: 즐겨찾기한 술만 목록 순서대로', () {
    final list = [sool('a', '탁주'), sool('b', '약주'), sool('c', '증류주')];
    expect(filterByIds(list, {'c', 'a'}).map((s) => s.id), ['a', 'c']);
    expect(filterByIds(list, {}), isEmpty);
  });

  group('shortBreweryName', () {
    test('회사 형태를 뗀다', () {
      expect(shortBreweryName('농업회사법인 주식회사 시트러스'), '시트러스');
      expect(shortBreweryName('㈜시트러스'), '시트러스');
      expect(shortBreweryName('농업회사법인 (주)덕두도가'), '덕두도가');
    });
    test('다 떼면 빈 글이 되는 이름은 그대로', () => expect(shortBreweryName('주식회사'), '주식회사'));
  });

  group('breweriesOf', () {
    final a = sool('a', '약주', brewery: '㈜시트러스', lat: 33.3, lng: 126.6);
    final b = sool('b', '과실주', brewery: '시트러스', lat: 33.3, lng: 126.6);
    final c = sool('c', '증류주', brewery: '토향', lat: 33.4, lng: 126.2);
    final noPlace = sool('d', '약주');

    test('같은 좌표의 술을 한 핀으로 묶고, 가장 짧은 이름을 쓴다', () {
      final pins = breweriesOf([a, b, c]);
      expect(pins, hasLength(2));
      expect(pins[0].name, '시트러스');
      expect(pins[0].sools.map((s) => s.id), ['a', 'b']);
    });
    test('좌표가 없는 술은 뺀다', () => expect(breweriesOf([noPlace]), isEmpty));
    test('핀 전화번호는 묶인 술 중 처음으로 번호가 있는 것을 쓴다', () {
      final noPhone = Sool.fromJson({...soolJson(id: 'e', lat: 33.3, lng: 126.6), 'phone': ''});
      expect(breweriesOf([noPhone, a]).first.phone, '064-767-9800');
    });
    test('핀으로 거르면 그 양조장 술만 남는다', () {
      final citrus = breweriesOf([a, b, c]).first;
      expect(filterByBrewery([a, b, c], citrus).map((s) => s.id), ['a', 'b']);
      expect(filterByBrewery([a, b, c], null), hasLength(3));
    });
  });

  group('관리자 입력 검사(parseSoolForm)', () {
    test('빈 숫자칸은 null, 수상은 빈 줄을 빼고 한 줄에 하나', () {
      final form = {
        ...emptySoolForm(),
        'name': ' 한라 ',
        'kind': '탁주',
        'brewery': '양조장',
        'volume_ml': '750',
        'abv': '6.5',
        'awards': '금상\n\n 은상 ',
      };
      final r = parseSoolForm(form);
      expect(r.errors, isEmpty);
      expect(r.input, containsPair('name', '한라'));
      expect(r.input!['abv'], 6.5);
      expect(r.input!['volume_ml'], 750);
      expect(r.input!['lat'], isNull);
      expect(r.input!['awards'], ['금상', '은상']);
    });

    test('꼭 적을 칸 · 범위 · 모양이 틀리면 칸마다 까닭', () {
      final r = parseSoolForm({
        ...emptySoolForm(),
        'abv': '120',
        'volume_ml': '1.5',
        'homepage': 'www.x',
        'phone': '전화',
      });
      expect(r.input, isNull);
      expect(r.errors.keys.toSet(), {'name', 'kind', 'brewery', 'abv', 'volume_ml', 'homepage', 'phone'});
    });

    test('고칠 술을 입력칸으로 바꿨다가 다시 읽으면 같은 값', () {
      final r = parseSoolForm(soolFormFrom(sool('jeju-001', '약주', lat: 33.4, lng: 126.5)));
      expect(r.errors, isEmpty);
      expect(r.input, containsPair('kind', '약주'));
      expect(r.input!['abv'], 25);
      expect(r.input!['lat'], 33.4);
    });
  });

  group('쪽 나누기(paging.dart)', () {
    test('appendPage: 뒤에 붙이고 이미 있는 줄은 버린다', () {
      expect(appendPage(['a', 'b'], ['b', 'c'], (s) => s), ['a', 'b', 'c']);
    });

    test('reloadLimit: 보고 있던 만큼, 20~100 사이', () {
      expect([reloadLimit(0), reloadLimit(45), reloadLimit(300)], [pageSize, 45, pageMax]);
    });

    test('CursorPage.fromJson: 마지막 쪽이면 nextCursor 는 null', () {
      final page = CursorPage.fromJson({
        'items': [
          {'id': 'a'},
        ],
        'total': 1,
        'next_cursor': null,
      }, (e) => e['id'] as String);
      expect(page.items, ['a']);
      expect((page.total, page.nextCursor), (1, null));
    });
  });

  group('관리자 체험 입력 검사(parseExperienceForm)', () {
    test('새 곳: 빈 줄 · 빈 프로그램을 버리고 slug 를 함께 보낸다', () {
      final form = emptyExperienceForm();
      final r = parseExperienceForm(
        {...form.fields, 'slug': 'hallim-brewery', 'name': ' 한림 양조 ', 'kinds': '막걸리 빚기\n\n '},
        [
          {...emptyProgramForm(), 'title': ' 막걸리 빚기 ', 'price': '30,000원'},
          emptyProgramForm(),
        ],
        isNew: true,
      );
      expect(r.errors, isEmpty);
      expect(r.input, containsPair('slug', 'hallim-brewery'));
      expect(r.input!['name'], '한림 양조');
      expect(r.input!['kinds'], ['막걸리 빚기']);
      expect((r.input!['programs'] as List).single, containsPair('title', '막걸리 빚기'));
    });

    test('칸마다 까닭, 프로그램 오류 번호는 화면 차례(앞의 빈 묶음을 셈)', () {
      final r = parseExperienceForm(
        {
          ...emptyExperienceForm().fields,
          'slug': 'Bad Slug',
          'homepage': 'www.x',
          'contact': '전화',
          'checked': '2026/12/07',
        },
        [
          emptyProgramForm(),
          {...emptyProgramForm(), 'price': '1원', 'contact': 'x'},
        ],
        isNew: true,
      );
      expect(r.input, isNull);
      expect(r.errors.keys.toSet(), {
        'slug',
        'name',
        'homepage',
        'contact',
        'checked',
        'programs.1.title',
        'programs.1.contact',
      });
    });

    test('고치기: 입력칸으로 바꿨다가 다시 읽으면 같은 값, slug 는 보내지 않는다', () {
      const place = ExperiencePlace(
        slug: 'gosori',
        name: '고소리',
        kinds: ['누룩 만들기'],
        checked: '2026-12-03',
        programs: [ExperienceProgram(title: '누룩', duration: '1시간', price: '40,000원')],
      );
      final form = experienceFormFrom(place);
      final r = parseExperienceForm(form.fields, form.programs, isNew: false);
      expect(r.errors, isEmpty);
      expect(r.input!.containsKey('slug'), isFalse);
      expect(r.input!['kinds'], ['누룩 만들기']);
      expect((r.input!['programs'] as List).single, containsPair('price', '40,000원'));
    });
  });

  group('챗봇 글 · 대화', () {
    test('질문을 다듬고 200자까지', () {
      expect(normalizeChatText('  고소리술   알려줘 '), '고소리술 알려줘');
      expect(normalizeChatText('가' * 300), hasLength(maxChatText));
    });

    test('서버에 보낼 대화: 최근 10개, 맨 앞은 사용자 질문', () {
      final many = [for (var i = 0; i < 15; i++) ChatMessage(role: i.isEven ? 'user' : 'bot', text: '$i')];
      final sent = historyForServer(many);
      expect(sent.length, lessThanOrEqualTo(maxChatHistory));
      expect(sent.first.isUser, isTrue);
      expect(sent.last.text, '14');
      expect(historyForServer(const [ChatMessage(role: 'bot', text: '안녕')]), isEmpty);
    });
  });

  group('normalizeFood', () {
    test('앞뒤 빈칸을 지우고 가운데 빈칸은 하나로 줄인다', () => expect(normalizeFood('  광어   회 '), '광어 회'));
    test('빈칸만 있으면 빈 값', () => expect(normalizeFood('   '), ''));
    test('서버가 받는 30자까지만 남긴다', () => expect(normalizeFood('가' * 40), hasLength(maxFoodLength)));
  });

  group('pickNote', () {
    final s = sool('a', '약주');
    test("AI 가 고른 술은 'AI 추천'을 앞에 붙인다", () {
      expect(pickNote(SoolPick(sool: s, score: 3, by: 'ai', reason: '감귤 향이 산뜻해요')), 'AI 추천 · 감귤 향이 산뜻해요');
    });
    test('규칙으로 고른 술은 이유만', () {
      expect(pickNote(SoolPick(sool: s, score: 2, by: 'rule', reason: '직접 언급: 삼겹살')), '직접 언급: 삼겹살');
    });
  });

  test('completeAnswers: 세 질문을 다 골라야 답이 완성된다', () {
    expect(completeAnswers({'strength': 'light', 'taste': 'sweet'}), isNull);
    final done = completeAnswers({'strength': 'light', 'taste': 'sweet', 'scent': 'any'})!;
    expect(done.toQuery(), {'strength': 'light', 'taste': 'sweet', 'scent': 'any'});
  });

  group('nextShelfCount', () {
    test('한 번에 9개씩 늘린다', () {
      expect(shelfStep, 9);
      expect(nextShelfCount(9, 40), 18);
    });
    test('넓은 화면은 6개씩', () => expect(nextShelfCount(gridStep, 40, step: gridStep), 12));
    test('전체 수를 넘지 않는다', () {
      expect(nextShelfCount(36, 40), 40);
      expect(nextShelfCount(3, 3), 3);
    });
  });

  group('webAssetUrl', () {
    test('웹 경로에 웹 주소를 붙인다', () {
      expect(
        webAssetUrl('/images/sool/takju.jpg', 'http://localhost:3000'),
        'http://localhost:3000/images/sool/takju.jpg',
      );
    });
    test('이미 완성된 주소는 그대로, 비었으면 null', () {
      expect(webAssetUrl('https://a.b/c.png', 'http://x'), 'https://a.b/c.png');
      expect(webAssetUrl(null, 'http://x'), isNull);
      expect(webAssetUrl('', 'http://x'), isNull);
    });
  });

  test('keepWords: 낱말 안에만 끊지 마 표시, 띄어쓰기 · _ 뒤는 끊을 수 있게', () {
    const j = '\u2060';
    expect(keepWords('전통주정보'), ['전', '통', '주', '정', '보'].join(j));
    expect(keepWords('가나 다'), ['가', '나 다'].join(j));
    expect(keepWords('가_나'), ['가', '_나'].join(j));
    // 표시를 빼면 원래 글과 같아야 합니다(뜻이 바뀌지 않음).
    expect(keepWords('공공데이터포털 「한국농수산식품유통공사_전통주정보」').replaceAll(j, ''), '공공데이터포털 「한국농수산식품유통공사_전통주정보」');
  });

  test('searchSools: 술 이름 · 양조장 이름으로 찾고, 띄어쓰기 · 대소문자는 무시', () {
    final list = [
      Sool.fromJson(soolJson(id: 'a', name: '감귤 막걸리', brewery: '제주샘주')),
      Sool.fromJson(soolJson(id: 'b', name: '고소리술', brewery: '제주고소리술익는집')),
      Sool.fromJson(soolJson(id: 'c', name: 'Omegi', brewery: 'Seongeup')),
    ];
    List<String> ids(String q) => searchSools(list, q).map((s) => s.id).toList();
    expect(ids('막걸리'), ['a']);
    expect(ids('제주 샘주'), ['a']);
    expect(ids('고소리'), ['b']);
    expect(ids('omegi'), ['c']);
    expect(ids('  '), ['a', 'b', 'c']); // 검색어가 비면 전부
    expect(ids('없는술'), isEmpty);
  });

  test('sameBreweryOthers: 같은 양조장의 다른 술만, 자기 자신은 빼고', () {
    final list = [sool('a', '탁주', brewery: '제주샘주'), sool('b', '약주', brewery: '제주샘주'), sool('c', '증류주', brewery: '다른곳')];
    expect(sameBreweryOthers(list, list[0]).map((s) => s.id), ['b']);
    expect(sameBreweryOthers(list, list[2]), isEmpty);
  });
}
