import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ratings.dart';
import 'safe_notifier.dart';

/// 내 별점을 어디에 둘지. 앱은 기기 저장소, 테스트는 메모리를 씁니다. (JSON 글 하나로 통째로 저장)
abstract class RatingStorage {
  Future<String?> read();
  Future<void> write(String raw);
}

/// 메모리에만 두는 저장소(테스트용, 앱을 끄면 사라짐).
class MemoryRatingStorage implements RatingStorage {
  MemoryRatingStorage([this._raw]);
  String? _raw;

  @override
  Future<String?> read() async => _raw;

  @override
  Future<void> write(String raw) async => _raw = raw;
}

/// 기기 저장소(shared_preferences). 로그인이 없는 앱이라 즐겨찾기처럼 이 기기에만 둡니다.
class DeviceRatingStorage implements RatingStorage {
  static const _key = 'sool_ratings';

  @override
  Future<String?> read() async => (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> write(String raw) async => (await SharedPreferences.getInstance()).setString(_key, raw);
}

/// 내 별점 표(술 id → 1~5). 별을 누르면 바로 화면에 반영하고, 저장은 뒤따라 합니다.
class RatingsController extends ChangeNotifier with SafeNotifier {
  RatingsController(this._storage);
  final RatingStorage _storage;

  Map<String, int> _ratings = const {};

  /// 별점 표(바꾸지 못하게 복사본)
  Map<String, int> get ratings => Map.unmodifiable(_ratings);

  /// 그 술의 내 별점(안 매겼으면 0)
  int of(String id) => _ratings[id] ?? 0;

  /// 저장소에서 꺼내 옵니다. 읽기에 실패해도 빈 별점으로 앱은 계속 씁니다.
  Future<void> load() async {
    try {
      final raw = await _storage.read();
      if (isDisposed) return;
      _ratings = parseRatings(raw);
      notifyListeners();
    } catch (_) {
      // 기기 저장소를 못 읽는 경우(드묾): 별점만 비어 보입니다.
    }
  }

  /// 별점을 매깁니다. 같은 별을 다시 누르면 지웁니다.
  Future<void> setRating(String id, int stars) async {
    _ratings = rate(_ratings, id, stars);
    notifyListeners();
    try {
      await _storage.write(encodeRatings(_ratings));
    } catch (_) {
      // 저장에 실패해도 이번 실행 동안은 화면에 남습니다.
    }
  }
}
