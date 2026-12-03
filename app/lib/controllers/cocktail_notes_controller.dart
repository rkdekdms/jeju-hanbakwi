import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../app_lang.dart';
import '../cocktail_notes.dart';
import '../models/sool.dart';
import 'safe_notifier.dart';

/// 내 칵테일 노트를 어디에 둘지. 앱은 기기 저장소, 테스트는 메모리를 씁니다. (JSON 글 하나로 통째로 저장)
abstract class NoteStorage {
  Future<String?> read();
  Future<void> write(String raw);
}

/// 메모리에만 두는 저장소(테스트용, 앱을 끄면 사라짐).
class MemoryNoteStorage implements NoteStorage {
  MemoryNoteStorage([this._raw]);
  String? _raw;

  @override
  Future<String?> read() async => _raw;

  @override
  Future<void> write(String raw) async => _raw = raw;
}

/// 기기 저장소(shared_preferences). 로그인이 없는 앱이라 즐겨찾기처럼 이 기기에만 둡니다.
class DeviceNoteStorage implements NoteStorage {
  static const _key = 'cocktail_notes';

  @override
  Future<String?> read() async => (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> write(String raw) async => (await SharedPreferences.getInstance()).setString(_key, raw);
}

/// 내 칵테일 노트 목록 + 바탕 술 고르기에 쓸 술 목록.
/// 검사 · 고치기 · 지우기는 cocktail_notes.dart 의 순수 함수가 하고, 여기는 읽고 쓰기만 합니다.
class CocktailNotesController extends ChangeNotifier with SafeNotifier {
  CocktailNotesController(this._storage, {String Function()? newId, String Function()? now})
    : _newId = newId ?? _randomId,
      _now = now ?? (() => DateTime.now().toUtc().toIso8601String());
  final NoteStorage _storage;
  final String Function() _newId;
  final String Function() _now;

  List<CocktailNote> _notes = const [];
  List<CocktailNote> get notes => List.unmodifiable(_notes);

  /// 서버의 술 목록(40가지). 꺼져 있거나 아직이면 null → 홈 칵테일의 바탕 술로 대신 고릅니다.
  List<Sool>? sools;

  static String _randomId() {
    final r = Random();
    return '${DateTime.now().microsecondsSinceEpoch}-${r.nextInt(1 << 32)}';
  }

  /// 저장소에서 꺼내 옵니다. 읽기에 실패해도 빈 노트로 앱은 계속 씁니다.
  Future<void> load() async {
    try {
      final raw = await _storage.read();
      if (isDisposed) return;
      _notes = parseNotes(raw);
      notifyListeners();
    } catch (_) {
      // 기기 저장소를 못 읽는 경우(드묾): 노트만 비어 보입니다.
    }
  }

  /// 바탕 술 목록을 서버에서 받습니다. 실패하면 null 그대로 두어 홈 칵테일 술로 고르게 합니다.
  Future<void> loadSools(ApiClient api, AppLang lang) async {
    try {
      final list = await api.getSools(lang: lang);
      if (isDisposed) return;
      sools = list.items;
      notifyListeners();
    } on ApiException {
      // 서버가 꺼져 있어도 노트는 적을 수 있습니다.
    }
  }

  /// 저장하고, 저장할 수 없으면 이유를 돌려줍니다(null = 저장됨).
  Future<NoteError?> save(NoteDraft draft, {String? id}) async {
    final result = saveNote(_notes, draft, id: id, now: _now(), newId: _newId());
    if (result.notes == null) return result.error;
    await _put(result.notes!);
    return null;
  }

  Future<void> remove(String id) => _put(removeNote(_notes, id));

  // 화면에 먼저 반영하고 저장은 뒤따라 합니다. 저장에 실패해도 이번 실행 동안은 화면에 남습니다.
  Future<void> _put(List<CocktailNote> next) async {
    _notes = next;
    notifyListeners();
    try {
      await _storage.write(encodeNotes(next));
    } catch (_) {}
  }
}
