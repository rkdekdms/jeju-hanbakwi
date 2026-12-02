import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'safe_notifier.dart';

/// 즐겨찾기한 술 id 를 어디에 둘지. 앱은 기기 저장소, 테스트는 메모리를 씁니다.
abstract class FavoriteStorage {
  Future<Set<String>> read();
  Future<void> write(Set<String> ids);
}

/// 메모리에만 두는 저장소(테스트용, 앱을 끄면 사라짐).
class MemoryFavoriteStorage implements FavoriteStorage {
  MemoryFavoriteStorage([Set<String>? ids]) : _ids = {...?ids};
  Set<String> _ids;

  @override
  Future<Set<String>> read() async => {..._ids};

  @override
  Future<void> write(Set<String> ids) async => _ids = {...ids};
}

/// 기기 저장소(shared_preferences). 로그인이 없는 앱이라 서버 대신 이 기기에만 둡니다.
/// 그래서 앱을 지우거나 다른 폰에서 열면 즐겨찾기가 없습니다.
class DeviceFavoriteStorage implements FavoriteStorage {
  static const _key = 'favorite_sools';

  @override
  Future<Set<String>> read() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(_key)};
  }

  @override
  Future<void> write(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.toList()..sort());
  }
}

/// 즐겨찾기한 술 id 묶음. 하트를 누르면 바로 화면에 반영하고, 저장은 뒤따라 합니다.
class FavoritesController extends ChangeNotifier with SafeNotifier {
  FavoritesController(this._storage);
  final FavoriteStorage _storage;

  Set<String> _ids = {};

  /// 즐겨찾기한 술 id(바꾸지 못하게 복사본)
  Set<String> get ids => Set.unmodifiable(_ids);
  int get count => _ids.length;
  bool contains(String id) => _ids.contains(id);

  /// 저장소에서 꺼내 옵니다. 읽기에 실패해도 빈 즐겨찾기로 앱은 계속 씁니다.
  Future<void> load() async {
    try {
      final saved = await _storage.read();
      if (isDisposed) return;
      _ids = saved;
      notifyListeners();
    } catch (_) {
      // 기기 저장소를 못 읽는 경우(드묾): 즐겨찾기만 비어 보이고 다른 화면은 그대로 동작합니다.
    }
  }

  Future<void> toggle(String id) async {
    _ids = {..._ids};
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
    try {
      await _storage.write(_ids);
    } catch (_) {
      // 저장에 실패해도 이번 실행 동안은 화면에 남습니다. 다음 실행에서 사라질 수 있습니다.
    }
  }
}
