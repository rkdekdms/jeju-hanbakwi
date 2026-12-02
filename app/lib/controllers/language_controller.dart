import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_lang.dart';
import '../brand.dart';
import 'safe_notifier.dart';

/// 고른 화면 언어를 어디에 둘지. 앱은 기기 저장소, 테스트는 메모리를 씁니다(즐겨찾기와 같은 방식).
abstract class LanguageStorage {
  Future<AppLang?> read();
  Future<void> write(AppLang lang);
}

/// 메모리에만 두는 저장소(테스트용, 앱을 끄면 사라짐).
class MemoryLanguageStorage implements LanguageStorage {
  MemoryLanguageStorage([this._lang]);
  AppLang? _lang;

  @override
  Future<AppLang?> read() async => _lang;

  @override
  Future<void> write(AppLang lang) async => _lang = lang;
}

/// 기기 저장소(shared_preferences). 한 번 영어로 바꾸면 다음에 켤 때도 영어로 시작하게 합니다.
class DeviceLanguageStorage implements LanguageStorage {
  static const _key = 'app_lang';

  @override
  Future<AppLang?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return AppLang.values.asNameMap()[prefs.getString(_key)];
  }

  @override
  Future<void> write(AppLang lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, lang.name);
  }
}

/// 화면 언어(기본 한국어). 바뀌면 문구를 다시 그리고, 술을 받는 컨트롤러들이 새 언어로 다시 받아 옵니다.
class LanguageController extends ChangeNotifier with SafeNotifier {
  LanguageController(this._storage);
  final LanguageStorage _storage;

  AppLang _lang = AppLang.ko;
  bool _chosen = false; // 저장된 값을 읽기 전에 사용자가 먼저 골랐는지

  AppLang get lang => _lang;
  Strings get strings => Strings.of(_lang);

  /// 저장된 언어를 꺼내 옵니다. 읽기에 실패하면 한국어로 계속 씁니다.
  Future<void> load() async {
    try {
      final saved = await _storage.read();
      // 읽는 사이 사용자가 버튼을 눌렀다면 그 선택을 덮어쓰지 않습니다.
      if (isDisposed || _chosen || saved == null || saved == _lang) return;
      _lang = saved;
      notifyListeners();
    } catch (_) {
      // 기기 저장소를 못 읽는 경우(드묾): 한국어로 시작합니다.
    }
  }

  Future<void> choose(AppLang lang) async {
    _chosen = true;
    if (lang == _lang) return; // 같은 언어를 또 누르면 다시 받아 오지 않게 알리지 않습니다
    _lang = lang;
    notifyListeners();
    try {
      await _storage.write(lang);
    } catch (_) {
      // 저장에 실패해도 이번 실행 동안은 고른 언어로 보입니다.
    }
  }
}
