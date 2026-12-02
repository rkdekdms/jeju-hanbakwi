// 화면 언어 컨트롤러와, 언어를 바꾸면 술을 받는 컨트롤러들이 새 언어로 다시 받는지 시험합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:jeju_hanbakwi/controllers/language_controller.dart';
import 'package:jeju_hanbakwi/controllers/load_status.dart';
import 'package:jeju_hanbakwi/controllers/pairing_controller.dart';
import 'package:jeju_hanbakwi/controllers/sools_controller.dart';
import 'package:jeju_hanbakwi/controllers/taste_controller.dart';

import '../support.dart';

void main() {
  group('LanguageController', () {
    test('처음엔 한국어, 저장된 영어를 불러오면 영어로 바뀌고 알린다', () async {
      final c = LanguageController(MemoryLanguageStorage(AppLang.en));
      expect(c.lang, AppLang.ko);
      var notified = 0;
      c.addListener(() => notified++);
      await c.load();
      expect(c.lang, AppLang.en);
      expect(c.strings, same(Strings.en));
      expect(notified, 1);
    });

    test('고르면 알리고 저장한다. 같은 언어를 또 고르면 알리지 않는다', () async {
      final storage = MemoryLanguageStorage();
      final c = LanguageController(storage);
      var notified = 0;
      c.addListener(() => notified++);
      await c.choose(AppLang.en);
      expect(c.lang, AppLang.en);
      expect(await storage.read(), AppLang.en); // 다시 켜도 영어로 시작
      await c.choose(AppLang.en);
      expect(notified, 1);
    });

    test('저장된 값을 읽기 전에 사용자가 고르면 그 선택을 덮어쓰지 않는다', () async {
      final c = LanguageController(MemoryLanguageStorage(AppLang.ko));
      await c.choose(AppLang.en);
      await c.load();
      expect(c.lang, AppLang.en);
    });

    test('저장소가 고장 나도 한국어로 계속 쓰고, 고르기도 된다', () async {
      final c = LanguageController(_BrokenStorage());
      await c.load();
      expect(c.lang, AppLang.ko);
      await c.choose(AppLang.en);
      expect(c.lang, AppLang.en);
    });
  });

  group('언어를 바꾸면 다시 받기', () {
    test('지도: 새 언어로 다시 받고, 고른 양조장은 그대로 둔다', () async {
      final api = FakeApi();
      final language = LanguageController(MemoryLanguageStorage());
      final c = SoolsController(api, FavoritesController(MemoryFavoriteStorage()), language);
      await c.load();
      c.select(c.allPins.last);
      final old = c.selected!;

      await language.choose(AppLang.en);
      await pumpEventQueue();
      expect(api.langCalls, [AppLang.ko, AppLang.en]);
      expect(c.status, LoadStatus.ready);
      expect(c.selected?.key, old.key);
      expect(c.selected, isNot(same(old))); // 새로 받은 핀으로 바뀜(이름이 새 언어)
    });

    test('음식 추천: 찾은 결과가 있으면 같은 음식을 새 언어로 다시 찾는다', () async {
      final api = FakeApi();
      final language = LanguageController(MemoryLanguageStorage());
      final c = PairingController(api, language);
      await c.search('치킨');
      await language.choose(AppLang.en);
      await pumpEventQueue();
      expect(api.pairingCalls, ['치킨', '치킨']);
      expect(api.langCalls, [AppLang.ko, AppLang.en]);
    });

    test('음식 추천 · 취향 추천: 아직 찾지 않았으면 언어를 바꿔도 서버를 부르지 않는다', () async {
      final api = FakeApi();
      final language = LanguageController(MemoryLanguageStorage());
      final pairing = PairingController(api, language);
      final taste = TasteController(api, language)..choose('strength', 'light');
      await language.choose(AppLang.en);
      await pumpEventQueue();
      expect(api.langCalls, isEmpty);
      expect(pairing.status, LoadStatus.idle);
      expect(taste.status, LoadStatus.idle);
    });

    test('취향 추천: 결과가 있으면 같은 답을 새 언어로 다시 받는다', () async {
      final api = FakeApi();
      final language = LanguageController(MemoryLanguageStorage());
      final c = TasteController(api, language)
        ..choose('strength', 'strong')
        ..choose('taste', 'clean')
        ..choose('scent', 'grain');
      await c.submit();
      await language.choose(AppLang.en);
      await pumpEventQueue();
      expect(api.tasteCalls, hasLength(2));
      expect(api.langCalls.last, AppLang.en);
    });

    test('닫은(dispose) 컨트롤러는 언어가 바뀌어도 다시 받지 않는다', () async {
      final api = FakeApi();
      final language = LanguageController(MemoryLanguageStorage());
      final c = SoolsController(api, FavoritesController(MemoryFavoriteStorage()), language);
      await c.load();
      c.dispose();
      await language.choose(AppLang.en);
      expect(api.langCalls, [AppLang.ko]);
    });
  });
}

/// 읽기 · 쓰기가 늘 실패하는 저장소
class _BrokenStorage implements LanguageStorage {
  @override
  Future<AppLang?> read() => Future.error(Exception('읽기 실패'));

  @override
  Future<void> write(AppLang lang) => Future.error(Exception('쓰기 실패'));
}
