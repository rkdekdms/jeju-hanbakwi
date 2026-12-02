// 화면 없이 컨트롤러만 시험합니다: 불러오기 · 거르기 · 추천 상태가 웹 훅(useSools · usePairing · useTaste)과 같게 바뀌는지.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/age_gate_controller.dart';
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
  Future<SoolPairing> getPairing(String food) {
    pairingCalls.add(food);
    return (pending[food] = Completer<SoolPairing>()).future;
  }
}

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
      final c = SoolsController(FakeApi());
      await c.load();
      expect(c.status, LoadStatus.ready);
      expect(c.all, hasLength(3));
      expect(c.allPins, hasLength(2)); // jeju-002 · 003 은 같은 좌표
    });

    test('서버가 꺼져 있으면 error + 문구, 다시 불러오면 ready', () async {
      final api = FakeApi(fail: true);
      final c = SoolsController(api);
      await c.load();
      expect(c.status, LoadStatus.error);
      expect(c.error, contains('서버에 연결할 수 없어요'));
      api.fail = false;
      await c.load();
      expect(c.status, LoadStatus.ready);
    });

    test('갈래를 고르면 핀과 목록이 줄고, 갈래를 바꾸면 고른 양조장은 풀린다', () async {
      final c = SoolsController(FakeApi());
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

  group('PairingController', () {
    test('처음엔 idle, 빈 글로는 찾지 않는다', () async {
      final api = FakeApi();
      final c = PairingController(api);
      expect(c.status, LoadStatus.idle);
      await c.search('   ');
      expect(api.pairingCalls, isEmpty);
    });

    test('음식 이름을 다듬어 묻고 결과를 받는다', () async {
      final api = FakeApi();
      final c = PairingController(api);
      await c.search('  광어   회 ');
      expect(api.pairingCalls, ['광어 회']);
      expect(c.status, LoadStatus.ready);
      expect(c.data!.items, hasLength(2));
    });

    test('오류 뒤 다시 찾기는 같은 음식으로', () async {
      final api = FakeApi(fail: true);
      final c = PairingController(api);
      await c.search('치킨');
      expect(c.status, LoadStatus.error);
      api.fail = false;
      await c.retry();
      expect(api.pairingCalls, ['치킨', '치킨']);
      expect(c.status, LoadStatus.ready);
    });

    test('빨리 두 번 찾으면 마지막 것만 반영한다(앞 응답이 늦게 와도)', () async {
      final api = SlowApi();
      final c = PairingController(api);
      final first = c.search('삼겹살');
      final second = c.search('치즈');
      api.pending['치즈']!.complete(pairingOf('치즈'));
      await second;
      api.pending['삼겹살']!.complete(pairingOf('삼겹살'));
      await first;
      expect(c.data!.food, '치즈');
    });
  });

  group('TasteController', () {
    test('세 개를 다 골라야 ready, 추천을 받으면 결과', () async {
      final api = FakeApi();
      final c = TasteController(api);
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
      final c = TasteController(FakeApi());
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
      final c = TasteController(FakeApi(fail: true));
      c
        ..choose('strength', 'light')
        ..choose('taste', 'sweet')
        ..choose('scent', 'any');
      await c.submit();
      expect(c.status, LoadStatus.error);
    });
  });
}
