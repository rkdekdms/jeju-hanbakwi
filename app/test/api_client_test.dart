// api_client.dart 가 docs/api.md 의 주소 · 쿼리로 부르고, 응답 · 오류를 알맞게 바꾸는지 가짜 서버(MockClient)로 시험합니다.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/models/sool.dart';

import 'support.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

void main() {
  late List<Uri> calls;

  ApiClient clientWith(http.Response Function(http.Request) handler) {
    calls = [];
    return ApiClient(
      baseUrl: 'http://api.test',
      client: MockClient((req) async {
        calls.add(req.url);
        return handler(req);
      }),
    );
  }

  test('getSools: GET /sools 의 목록 · 출처를 읽는다(한글 포함)', () async {
    final api = clientWith((_) => jsonResponse(soolListJson([soolJson()])));
    final list = await api.getSools();
    expect(calls.single.toString(), 'http://api.test/sools');
    expect(list.total, 1);
    expect(list.items.single.name, '귀감');
    expect(list.items.single.awards, ['2023 몽드셀렉션 금상']);
    expect(list.source.name, '한국농수산식품유통공사_전통주정보');
  });

  test('getPairing: 음식 이름을 food 쿼리로 보내고 by · reason 을 읽는다', () async {
    final api = clientWith(
      (_) => jsonResponse({
        'food': '광어 회',
        'mode': 'ai',
        'families': ['해산물'],
        'items': [
          {'sool': soolJson(), 'score': 3, 'by': 'ai', 'reason': '산뜻해요'},
        ],
        'total': 1,
      }),
    );
    final r = await api.getPairing('광어 회');
    expect(calls.single.path, '/sools/pairing');
    expect(calls.single.queryParameters, {'food': '광어 회'});
    expect(r.mode, 'ai');
    expect(r.items.single.byAi, isTrue);
  });

  test('postChat: 대화를 JSON 본문으로 POST 하고 답 · 술 · quota 를 읽는다', () async {
    late http.Request sent;
    final api = clientWith((req) {
      sent = req;
      return jsonResponse({
        'reply': '고소리술은 증류주예요.',
        'mode': 'ai',
        'sools': [soolJson()],
        'quota': {'free_total': 10, 'free_left': 9, 'own_key': false},
      });
    });
    final r = await api.postChat(
      const [ChatMessage(role: 'user', text: '고소리술?')],
      lang: AppLang.en,
      deviceId: 'device-1234',
    );
    expect(sent.method, 'POST');
    expect(calls.single.toString(), 'http://api.test/sools/chat?lang=en');
    expect(sent.headers['X-Device-Id'], 'device-1234');
    expect(jsonDecode(utf8.decode(sent.bodyBytes)), {
      'messages': [
        {'role': 'user', 'text': '고소리술?'},
      ],
    });
    expect(r.reply, '고소리술은 증류주예요.');
    expect(r.sools.single.name, '귀감');
    expect(r.quota!.freeLeft, 9);
  });

  test('관리자: 비밀번호를 헤더로, 찾기는 GET · 고치기 PUT · 숨기기 DELETE · 되살리기 POST', () async {
    final sent = <http.Request>[];
    final api = clientWith((req) {
      sent.add(req);
      if (req.url.path == '/admin/sools' && req.method == 'GET') {
        return jsonResponse({
          'items': [
            {...soolJson(), 'hidden': true},
          ],
          'total': 21,
          'next_cursor': 'WzEsImplanUtMDAyIl0',
        });
      }
      return jsonResponse({...soolJson(), 'hidden': req.method == 'DELETE'});
    });
    final list = await api.adminListSools('pw', q: ' 귀감 ', status: 'hidden');
    expect(list.items.single.hidden, isTrue);
    expect(list.total, 21);
    expect(list.nextCursor, 'WzEsImplanUtMDAyIl0');
    expect(calls.last.queryParameters, {'status': 'hidden', 'limit': '20', 'q': '귀감'});
    await api.adminListSools('pw', cursor: 'WzEsImplanUtMDAyIl0', limit: 5);
    expect(calls.last.queryParameters, {'status': 'all', 'limit': '5', 'cursor': 'WzEsImplanUtMDAyIl0'});
    await api.adminSaveSool('pw', {'name': '귀감'}, id: 'jeju-002');
    await api.adminSaveSool('pw', {'name': '새 술'});
    final hidden = await api.adminSetHidden('pw', 'jeju-002', hidden: true);
    await api.adminSetHidden('pw', 'jeju-002', hidden: false);
    expect(
      [for (final r in sent) '${r.method} ${r.url.path}'],
      [
        'GET /admin/sools',
        'GET /admin/sools',
        'PUT /admin/sools/jeju-002',
        'POST /admin/sools',
        'DELETE /admin/sools/jeju-002',
        'POST /admin/sools/jeju-002/restore',
      ],
    );
    expect(sent.every((r) => r.headers['X-Admin-Password'] == 'pw'), isTrue);
    expect(jsonDecode(utf8.decode(sent[2].bodyBytes)), {'name': '귀감'});
    expect(hidden.hidden, isTrue);
  });

  test('getTaste: 세 답을 쿼리로 보낸다', () async {
    final api = clientWith((_) => jsonResponse({'items': <Object>[], 'total': 0}));
    final r = await api.getTaste(const TasteAnswers(strength: 'strong', taste: 'clean', scent: 'grain'));
    expect(calls.single.path, '/sools/taste');
    expect(calls.single.queryParameters, {'strength': 'strong', 'taste': 'clean', 'scent': 'grain'});
    expect(r.total, 0);
  });

  test('영어(lang=en)면 모든 술 주소에 lang=en 을 붙이고, 한국어면 붙이지 않는다', () async {
    final api = clientWith((req) {
      if (req.url.path == '/sools') return jsonResponse(soolListJson([soolJson()]));
      if (req.url.path == '/sools/jeju-002') return jsonResponse(soolJson());
      if (req.url.path == '/sools/pairing') {
        return jsonResponse({'food': '치킨', 'mode': 'rule', 'families': <String>[], 'items': <Object>[], 'total': 0});
      }
      return jsonResponse({'items': <Object>[], 'total': 0});
    });
    const answers = TasteAnswers(strength: 'strong', taste: 'clean', scent: 'grain');
    await api.getSools(lang: AppLang.en);
    await api.getSool('jeju-002', lang: AppLang.en);
    await api.getPairing('치킨', lang: AppLang.en);
    await api.getTaste(answers, lang: AppLang.en);
    expect(calls[0].toString(), 'http://api.test/sools?lang=en');
    expect(calls[1].queryParameters, {'lang': 'en'});
    expect(calls[2].queryParameters, {'food': '치킨', 'lang': 'en'}); // 음식 이름은 한국어 그대로
    expect(calls[3].queryParameters, {'strength': 'strong', 'taste': 'clean', 'scent': 'grain', 'lang': 'en'});

    await api.getSools(lang: AppLang.ko);
    expect(calls.last.toString(), 'http://api.test/sools'); // 한국어는 서버 기본값
  });

  test('getSool: 없는 술은 서버의 detail 문구로 ApiException(404)', () async {
    final api = clientWith((_) => jsonResponse({'detail': '술을 찾을 수 없어요'}, 404));
    await expectLater(
      api.getSool('jeju-999'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 404)
            .having((e) => e.message, 'message', '술을 찾을 수 없어요'),
      ),
    );
    expect(calls.single.path, '/sools/jeju-999');
  });

  test('detail 이 없는 오류는 기본 문구', () async {
    final api = clientWith((_) => http.Response('oops', 500));
    await expectLater(api.getSools(), throwsA(isA<ApiException>().having((e) => e.message, 'message', '서버 오류 (500)')));
  });

  test('서버에 닿지 못하면 앱이 죽지 않고 안내 문구', () async {
    final api = ApiClient(baseUrl: 'http://api.test', client: MockClient((_) => throw Exception('connection refused')));
    await expectLater(api.getSools(), throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', isNull)));
  });

  test('Sool.fromJson: 없을 수 있는 값(null · 빈 칸)을 견딘다', () {
    final s = Sool.fromJson({
      'id': 'jeju-040',
      'name': '이름만',
      'kind': '약주',
      'abv': null,
      'volume_ml': null,
      'lat': null,
      'lng': null,
      'image_url': null,
      'image_source_url': null,
    });
    expect(s.abv, isNull);
    expect(s.intro, '');
    expect(s.awards, isEmpty);
    expect(s.lat, isNull);
  });
}
