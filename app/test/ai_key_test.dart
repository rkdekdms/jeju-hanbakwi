// AI 음식 추천 횟수 · 내 API 키: 순수 함수(ai_key.dart), 저장(AiKeyController), 화면(추천 탭의 AiQuotaNote).
// 웹 web/src/lib/aiKey.test.ts 와 같은 경우를 시험합니다.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/ai_key.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/ai_key_controller.dart';
import 'package:jeju_hanbakwi/models/sool.dart';

import 'support.dart';

const ko = Strings.ko;
const quota = AiQuota(freeTotal: 3, freeLeft: 2, ownKey: false);
final key = 'AIza${'x' * 35}';

AiQuota quotaWith({
  int freeLeft = 2,
  bool ownKey = false,
  bool keyError = false,
  bool limited = false,
}) => AiQuota(
  freeTotal: 3,
  freeLeft: freeLeft,
  ownKey: ownKey,
  keyError: keyError,
  limited: limited,
);

void main() {
  group('ai_key.dart', () {
    test('isApiKeyShape: 서버와 같은 모양(영문 · 숫자 · _ - 20~100자)만', () {
      expect(isApiKeyShape(key), isTrue);
      expect(isApiKeyShape('  $key '), isTrue); // 앞뒤 빈칸은 봐줌
      expect(isApiKeyShape('짧은키'), isFalse);
      expect(isApiKeyShape('AIza xxxxxxxxxxxxxxxxxxxxxxxx'), isFalse);
    });

    test('makeDeviceId: 서버가 받는 모양(16진수 32자)', () {
      final id = makeDeviceId(Random(1));
      expect(id, hasLength(32));
      expect(isDeviceId(id), isTrue);
      expect(isDeviceId(null), isFalse);
    });

    test('maskKey: 앞뒤 4자만 보여 준다', () {
      expect(maskKey('AIzaSyABCDEFGHIJ1234'), 'AIza••••1234');
      expect(maskKey('abc'), '••••');
    });

    test('quotaState: 틀린 키 > 내 키 > 다 씀 > IP 한도 > 무료 남음', () {
      expect(quotaState(quota), QuotaState.free);
      expect(quotaState(quotaWith(freeLeft: 0)), QuotaState.used);
      expect(quotaState(quotaWith(limited: true)), QuotaState.limited);
      expect(
        quotaState(quotaWith(freeLeft: 0, ownKey: true)),
        QuotaState.ownKey,
      );
      expect(
        quotaState(quotaWith(ownKey: true, keyError: true)),
        QuotaState.keyError,
      );
    });

    test('AiQuota.fromJson: 서버 응답 모양', () {
      final q = AiQuota.fromJson({
        'free_total': 3,
        'free_left': 0,
        'own_key': true,
        'key_error': true,
        'limited': false,
      });
      expect((q.freeLeft, q.ownKey, q.keyError), (0, true, true));
    });
  });

  group('AiKeyController', () {
    test('처음 열면 기기 번호를 만들어 저장하고, 다음에도 같은 번호를 쓴다', () async {
      final storage = MemoryAiKeyStorage();
      final first = AiKeyController(storage);
      await first.load();
      expect(isDeviceId(first.deviceId), isTrue);
      final again = AiKeyController(storage);
      await again.load();
      expect(again.deviceId, first.deviceId);
    });

    test('모양이 맞는 키만 저장하고, 지우면 사라진다', () async {
      final storage = MemoryAiKeyStorage();
      final c = AiKeyController(storage);
      await c.load();
      expect(await c.save('짧은키'), isFalse);
      expect(c.key, isNull);
      expect(await c.save(' $key '), isTrue);
      expect(c.key, key);
      expect(await storage.read(AiKeyController.keyName), key);
      await c.clear();
      expect(c.key, isNull);
      expect(await storage.read(AiKeyController.keyName), isNull);
    });
  });

  group('추천 탭', () {
    Future<FakeApi> openPairing(
      WidgetTester tester, {
      Map<String, dynamic>? quotaJson,
    }) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = FakeApi()..quota = quotaJson;
      await tester.pumpWidget(
        TamraApp(
          api: api,
          aiKeyStorage: MemoryAiKeyStorage({'tamra_device_id': 'device-0001'}),
        ),
      );
      await tester.pump();
      await tester.tap(find.text(ko.ageYes));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ko.pairingNav));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ko.recommendByFood)); // 처음엔 아무 방법도 안 열려 있음
      await tester.pumpAndSettle();
      await tester.tap(find.text('치킨'));
      await tester.pumpAndSettle();
      return api;
    }

    Map<String, dynamic> json({
      int left = 2,
      bool own = false,
      bool keyError = false,
    }) => {
      'free_total': 3,
      'free_left': left,
      'own_key': own,
      'key_error': keyError,
      'limited': false,
    };

    testWidgets('기기 번호를 함께 보내고, 무료가 남으면 남은 수만(키 칸은 숨김)', (tester) async {
      final api = await openPairing(tester, quotaJson: json());
      expect(api.pairingAuth.single, (deviceId: 'device-0001', apiKey: null));
      expect(
        find.text(ko.aiFreeLeft(2, 3), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text(ko.aiKeyTitle, skipOffstage: false), findsNothing);
    });

    testWidgets('무료를 다 쓰면 키 칸 → 틀린 모양은 거절, 맞는 키를 저장하면 그 키로 다시 찾는다', (
      tester,
    ) async {
      final api = await openPairing(tester, quotaJson: json(left: 0));
      final field = find.widgetWithText(TextField, ko.aiKeyLabel);
      await tester.scrollUntilVisible(
        field,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(ko.aiUsed), findsOneWidget);

      await tester.enterText(field, '짧은키');
      await tester.tap(find.text(ko.aiKeySave));
      await tester.pumpAndSettle();
      expect(find.text(ko.aiKeyBadShape), findsOneWidget);
      expect(api.pairingCalls, hasLength(1));

      api.quota = json(left: 0, own: true);
      await tester.enterText(field, key);
      await tester.tap(find.text(ko.aiKeySave));
      await tester.pumpAndSettle();
      expect(api.pairingCalls, ['치킨', '치킨']);
      expect(api.pairingAuth.last.apiKey, key);
      expect(find.text(ko.aiOwnKey, skipOffstage: false), findsOneWidget);
      expect(
        find.text(ko.aiKeySaved(maskKey(key)), skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('내 키가 틀리면 "키를 확인해 주세요"', (tester) async {
      await openPairing(
        tester,
        quotaJson: json(left: 0, own: true, keyError: true),
      );
      expect(find.text(ko.aiKeyError, skipOffstage: false), findsOneWidget);
    });

    testWidgets('옛 서버(quota 없음)면 안내를 그리지 않는다', (tester) async {
      await openPairing(tester);
      expect(find.text(ko.aiFreeLeft(2, 3), skipOffstage: false), findsNothing);
      expect(find.text(ko.aiUsed, skipOffstage: false), findsNothing);
    });
  });
}
