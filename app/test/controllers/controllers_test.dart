// 화면 없이 컨트롤러만 시험합니다: 불러오기 · 거르기 · 추천 상태가 웹 훅(useSools · usePairing · useTaste)과 같게 바뀌는지.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/controllers/admin_controller.dart';
import 'package:jeju_hanbakwi/controllers/admin_experiences_controller.dart';
import 'package:jeju_hanbakwi/controllers/age_gate_controller.dart';
import 'package:jeju_hanbakwi/controllers/chat_controller.dart';
import 'package:jeju_hanbakwi/controllers/experiences_controller.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:jeju_hanbakwi/controllers/language_controller.dart';
import 'package:jeju_hanbakwi/controllers/load_status.dart';
import 'package:jeju_hanbakwi/controllers/pairing_controller.dart';
import 'package:jeju_hanbakwi/controllers/sools_controller.dart';
import 'package:jeju_hanbakwi/controllers/taste_controller.dart';
import 'package:jeju_hanbakwi/models/sool.dart';

import '../support.dart';

/// 응답을 손으로 풀어 주는 가짜 서버: 늦게 온 앞 응답이 뒤 결과를 덮지 않는지 볼 때 씁니다.
class SlowApi extends FakeApi {
  final pending = <String, Completer<SoolPairing>>{};

  @override
  Future<SoolPairing> getPairing(String food, {AppLang lang = AppLang.ko, String? deviceId, String? apiKey}) {
    pairingCalls.add(food);
    return (pending[food] = Completer<SoolPairing>()).future;
  }
}

/// 한국어로 시작하는 언어 컨트롤러(메모리 저장소)
LanguageController korean() => LanguageController(MemoryLanguageStorage());

SoolPairing pairingOf(String food) =>
    SoolPairing(food: food, mode: 'rule', families: const [], items: const [], total: 0);

void main() {
  group('AgeGateController', () {
    test('처음엔 묻고, 예 → ok, 아니요 → declined, 다시 답하기 → ask', () {
      final c = AgeGateController();
      expect(c.status, AgeGateStatus.ask);
      c.decline();
      expect(c.status, AgeGateStatus.declined);
      c.retry();
      expect(c.status, AgeGateStatus.ask);
      c.confirm();
      expect(c.status, AgeGateStatus.ok);
    });
  });

  group('SoolsController', () {
    test('불러오면 ready, 양조장은 같은 좌표끼리 묶인다', () async {
      final c = SoolsController(FakeApi(), FavoritesController(MemoryFavoriteStorage()), korean());
      await c.load();
      expect(c.status, LoadStatus.ready);
      expect(c.all, hasLength(3));
      expect(c.allPins, hasLength(2)); // jeju-002 · 003 은 같은 좌표
    });

    test('서버가 꺼져 있으면 error + 문구, 다시 불러오면 ready', () async {
      final api = FakeApi(fail: true);
      final c = SoolsController(api, FavoritesController(MemoryFavoriteStorage()), korean());
      await c.load();
      expect(c.status, LoadStatus.error);
      expect(c.error, contains('서버에 연결할 수 없어요'));
      api.fail = false;
      await c.load();
      expect(c.status, LoadStatus.ready);
    });

    test('갈래를 고르면 핀과 목록이 줄고, 갈래를 바꾸면 고른 양조장은 풀린다', () async {
      final c = SoolsController(FakeApi(), FavoritesController(MemoryFavoriteStorage()), korean());
      await c.load();
      c.select(c.allPins.last); // 시트러스(2가지)
      expect(c.shown.map((s) => s.id), ['jeju-002', 'jeju-003']);
      c.chooseGroup('탁주');
      expect(c.selected, isNull);
      expect(c.shown.map((s) => s.id), ['jeju-003']);
      expect(c.pins, hasLength(1));
      expect(c.countOf('약주'), 1);
      expect(c.countOf(null), 3);
    });
  });

  group('FavoritesController', () {
    test('저장된 즐겨찾기를 불러오고, 누르면 넣고 다시 누르면 뺀 뒤 저장한다', () async {
      final storage = MemoryFavoriteStorage({'jeju-002'});
      final f = FavoritesController(storage);
      await f.load();
      expect(f.contains('jeju-002'), isTrue);

      await f.toggle('jeju-003');
      expect(f.ids, {'jeju-002', 'jeju-003'});
      await f.toggle('jeju-002');
      expect(f.ids, {'jeju-003'});
      expect(await storage.read(), {'jeju-003'}); // 다시 켜도 남도록 저장됨
    });

    test('저장소를 못 읽어도 빈 즐겨찾기로 계속 쓴다', () async {
      final f = FavoritesController(_BrokenStorage());
      await f.load();
      expect(f.count, 0);
      await f.toggle('jeju-002'); // 저장 실패도 화면에는 반영
      expect(f.contains('jeju-002'), isTrue);
    });

    test('지도 컨트롤러: 즐겨찾기를 고르면 즐겨찾기한 술만, 하트를 빼면 목록에서도 빠진다', () async {
      final f = FavoritesController(MemoryFavoriteStorage({'jeju-003'}));
      await f.load();
      final c = SoolsController(FakeApi(), f, korean());
      await c.load();
      expect(c.favoriteCount, 1);

      c.chooseFavorites();
      expect(c.onlyFavorites, isTrue);
      expect(c.shown.map((s) => s.id), ['jeju-003']);

      await f.toggle('jeju-003');
      expect(c.shown, isEmpty);

      c.chooseGroup(null); // 다른 칩을 누르면 즐겨찾기 보기를 끝냄
      expect(c.onlyFavorites, isFalse);
      expect(c.shown, hasLength(3));
    });
  });

  group('PairingController', () {
    test('처음엔 idle, 빈 글로는 찾지 않는다', () async {
      final api = FakeApi();
      final c = PairingController(api, korean());
      expect(c.status, LoadStatus.idle);
      await c.search('   ');
      expect(api.pairingCalls, isEmpty);
    });

    test('음식 이름을 다듬어 묻고 결과를 받는다', () async {
      final api = FakeApi();
      final c = PairingController(api, korean());
      await c.search('  광어   회 ');
      expect(api.pairingCalls, ['광어 회']);
      expect(c.status, LoadStatus.ready);
      expect(c.data!.items, hasLength(2));
    });

    test('오류 뒤 다시 찾기는 같은 음식으로', () async {
      final api = FakeApi(fail: true);
      final c = PairingController(api, korean());
      await c.search('치킨');
      expect(c.status, LoadStatus.error);
      api.fail = false;
      await c.retry();
      expect(api.pairingCalls, ['치킨', '치킨']);
      expect(c.status, LoadStatus.ready);
    });

    test('빨리 두 번 찾으면 마지막 것만 반영한다(앞 응답이 늦게 와도)', () async {
      final api = SlowApi();
      final c = PairingController(api, korean());
      final first = c.search('삼겹살');
      final second = c.search('치즈');
      api.pending['치즈']!.complete(pairingOf('치즈'));
      await second;
      api.pending['삼겹살']!.complete(pairingOf('삼겹살'));
      await first;
      expect(c.data!.food, '치즈');
    });
  });

  group('관리자 목록 더 보기(커서)', () {
    List<Map<String, dynamic>> many(int n) => [
      for (var i = 1; i <= n; i++) soolJson(id: 'jeju-${i.toString().padLeft(3, '0')}', name: '술$i', kind: '약주'),
    ];

    test('20개씩 받고, 더 보기로 이어 붙이다가 마지막 쪽에서 멈춘다', () async {
      final api = FakeApi(sools: many(45));
      final c = AdminController(api);
      await c.login(FakeApi.adminPassword);
      expect(c.items.length, 20);
      expect((c.total, c.hasMore), (45, true));
      await c.loadMore();
      await c.loadMore();
      expect(c.items.length, 45);
      expect(c.items.map((i) => i.sool.id).toSet().length, 45); // 겹침 없음
      expect(c.hasMore, isFalse);
      expect(api.listCalls.map((call) => call.cursor), [null, 'jeju-020', 'jeju-040']);
    });

    test('숨긴 뒤에는 보던 만큼(40) 다시 불러오고, 찾기를 바꾸면 처음 20개부터', () async {
      final api = FakeApi(sools: many(45));
      final c = AdminController(api);
      await c.login(FakeApi.adminPassword);
      await c.loadMore();
      expect(await c.setHidden('jeju-030', hidden: true), isNull);
      expect(api.listCalls.last, (cursor: null, limit: 40));
      expect(c.items.length, 40);
      await c.search('', 'hidden');
      expect(api.listCalls.last, (cursor: null, limit: 20));
      expect(c.items.map((i) => i.sool.id), ['jeju-030']);
    });

    test('커서가 틀리면(400) 처음부터 다시 찾는다', () async {
      final api = FakeApi(sools: many(25));
      final c = AdminController(api);
      await c.login(FakeApi.adminPassword);
      c.nextCursor = 'bad';
      await c.loadMore();
      expect(c.moreError, isNull);
      expect(c.items.length, 20);
      expect(c.nextCursor, 'jeju-020');
    });
  });

  group('AdminController', () {
    test('틀린 비밀번호는 안내, 맞으면 들어가서 목록을 불러온다', () async {
      final c = AdminController(FakeApi());
      await c.login('wrong');
      expect(c.loggedIn, isFalse);
      expect(c.loginError, isNotNull);
      await c.login(FakeApi.adminPassword);
      expect(c.loggedIn, isTrue);
      expect(c.listStatus, LoadStatus.ready);
      expect(c.items, hasLength(3));
    });

    test('찾기 · 숨김 거르기 · 숨기기 뒤 목록을 다시 불러온다', () async {
      final api = FakeApi();
      final c = AdminController(api);
      await c.login(FakeApi.adminPassword);
      await c.search('오메기', 'all');
      expect(c.items.map((i) => i.sool.name), ['오메기술']);
      expect(await c.setHidden('jeju-001', hidden: true), isNull);
      await c.search('', 'hidden');
      expect(c.items.map((i) => i.sool.id), ['jeju-001']);
    });

    test('저장: 새 술은 id 없이, 서버 오류는 글로 돌려준다', () async {
      final api = FakeApi();
      final c = AdminController(api);
      await c.login(FakeApi.adminPassword);
      expect(await c.save({'name': '새 술'}), isNull);
      expect(api.adminSaves.single.id, isNull);
      api.fail = true;
      expect(await c.save({'name': '또'}, id: 'jeju-001'), contains('서버'));
    });
  });

  group('AdminExperiencesController', () {
    test('관리자 비밀번호를 빌려 찾고, 숨긴 뒤 숨긴 곳만 거른다', () async {
      final api = FakeApi();
      final admin = AdminController(api);
      final c = AdminExperiencesController(api, admin);
      await c.search('', 'all');
      expect(c.listStatus, LoadStatus.idle); // 들어가기 전에는 부르지 않음
      await admin.login(FakeApi.adminPassword);
      await c.search('고소리', 'all');
      expect(c.items.map((i) => i.place.slug), ['gosori']);
      expect(await c.setHidden('gosori', hidden: true), isNull);
      await c.search('', 'hidden');
      expect(c.items.map((i) => i.place.slug), ['gosori']);
    });

    test('저장: 새 곳은 slug 없이 보내고, 서버 오류는 글로 돌려준다', () async {
      final api = FakeApi();
      final admin = AdminController(api);
      final c = AdminExperiencesController(api, admin);
      await admin.login(FakeApi.adminPassword);
      expect(await c.save({'slug': 'new-place', 'name': '새 곳', 'programs': <Object>[]}), isNull);
      expect(api.experienceSaves.single.slug, isNull);
      expect(c.items.map((i) => i.place.slug), contains('new-place'));
      api.fail = true;
      expect(await c.save({'name': '또'}, slug: 'gosori'), contains('서버'));
    });
  });

  group('ExperiencesController', () {
    test('불러오면 준비, 서버가 꺼지면 오류 글, 다시 부르면 준비', () async {
      final api = FakeApi(fail: true);
      final c = ExperiencesController(api, korean());
      await c.load();
      expect(c.status, LoadStatus.error);
      expect(c.error, contains('서버'));
      api.fail = false;
      await c.load();
      expect(c.status, LoadStatus.ready);
      expect(c.data!.items, hasLength(4));
    });

    test('언어를 바꾸면 그 언어로 다시 불러온다', () async {
      final api = FakeApi();
      final language = korean();
      final c = ExperiencesController(api, language);
      await c.load();
      await language.choose(AppLang.en);
      await pumpEventQueue();
      expect(api.experienceLangs, [AppLang.ko, AppLang.en]);
      c.dispose();
    });
  });

  group('ChatController', () {
    test('빈 글은 보내지 않고, 질문을 다듬어 묻고 답과 술을 더한다', () async {
      final api = FakeApi();
      final c = ChatController(api, korean());
      expect(c.send('   '), isFalse);
      expect(c.send('  고소리술   알려줘 '), isTrue);
      expect(c.loading, isTrue);
      await pumpEventQueue();
      expect(api.chatCalls.single.map((m) => m.text), ['고소리술 알려줘']);
      expect(c.loading, isFalse);
      expect(c.messages.map((m) => m.role), ['user', 'bot']);
      expect(c.messages.last.sools.single.name, '귀감');
    });

    test('두 번째 질문은 앞 대화와 함께 보낸다', () async {
      final api = FakeApi();
      final c = ChatController(api, korean());
      c.send('첫 질문');
      await pumpEventQueue();
      c.send('둘째 질문');
      await pumpEventQueue();
      expect(api.chatCalls.last.map((m) => m.role), ['user', 'bot', 'user']);
      expect(c.messages, hasLength(4));
    });

    test('오류 뒤 다시 묻기는 같은 질문으로, 새 대화는 비운다', () async {
      final api = FakeApi(fail: true);
      final c = ChatController(api, korean());
      c.send('치킨');
      await pumpEventQueue();
      expect(c.error, isNotNull);
      expect(c.messages.single.isUser, isTrue);
      api.fail = false;
      c.retry();
      await pumpEventQueue();
      expect(api.chatCalls.map((m) => m.single.text), ['치킨', '치킨']);
      expect(c.error, isNull);
      c.reset();
      expect(c.messages, isEmpty);
    });
  });

  group('TasteController', () {
    test('세 개를 다 골라야 ready, 추천을 받으면 결과', () async {
      final api = FakeApi();
      final c = TasteController(api, korean());
      expect(c.touched, isFalse);
      c.choose('strength', 'strong');
      c.choose('taste', 'clean');
      expect(c.ready, isFalse);
      await c.submit(); // 아직 다 안 골라서 묻지 않음
      expect(api.tasteCalls, isEmpty);
      c.choose('scent', 'grain');
      expect(c.ready, isTrue);
      await c.submit();
      expect(api.tasteCalls.single.toQuery(), {'strength': 'strong', 'taste': 'clean', 'scent': 'grain'});
      expect(c.status, LoadStatus.ready);
      expect(c.data!.items.single.reasons, hasLength(2));
    });

    test('다시 고르기는 답과 결과를 모두 비운다', () async {
      final c = TasteController(FakeApi(), korean());
      c
        ..choose('strength', 'light')
        ..choose('taste', 'sweet')
        ..choose('scent', 'any');
      await c.submit();
      c.reset();
      expect(c.picked, isEmpty);
      expect(c.status, LoadStatus.idle);
      expect(c.touched, isFalse);
    });

    test('서버가 꺼져 있으면 error', () async {
      final c = TasteController(FakeApi(fail: true), korean());
      c
        ..choose('strength', 'light')
        ..choose('taste', 'sweet')
        ..choose('scent', 'any');
      await c.submit();
      expect(c.status, LoadStatus.error);
    });
  });
}

/// 읽기 · 쓰기가 늘 실패하는 저장소(기기 저장소가 고장 난 경우를 흉내 냄)
class _BrokenStorage implements FavoriteStorage {
  @override
  Future<Set<String>> read() => Future.error(Exception('읽기 실패'));

  @override
  Future<void> write(Set<String> ids) => Future.error(Exception('쓰기 실패'));
}
