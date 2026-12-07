import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../app_lang.dart';
import '../gift.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import 'ai_key_controller.dart';
import 'language_controller.dart';
import 'load_status.dart';
import 'safe_notifier.dart';

/// 음식에 맞는 제주 술: 찾기를 누르면 서버(GET /sools/pairing)에 묻습니다.
/// 상태: 아직 안 찾음(idle) · 찾는 중 · 오류 · 결과.
class PairingController extends ChangeNotifier with SafeNotifier {
  PairingController(this._api, this._language, [this._aiKey])
    : _normalize = normalizeFood {
    _fetch = _api.getPairing;
    // 결과의 술 글은 언어별로 오므로, 이미 찾은 결과가 있으면 새 언어로 다시 찾습니다.
    _language.addListener(_onLanguage);
  }

  /// 선물 고르기(GET /sools/gift): 같은 상태 흐름에 묻는 주소와 다듬는 방법만 다릅니다.
  PairingController.gift(this._api, this._language, [this._aiKey])
    : _normalize = normalizeWish {
    _fetch = _api.getGift;
    _language.addListener(_onLanguage);
  }

  final ApiClient _api;
  late final Future<SoolPairing> Function(
    String text, {
    AppLang lang,
    String? deviceId,
    String? apiKey,
  })
  _fetch;
  final String Function(String) _normalize;
  final LanguageController _language;
  final AiKeyController? _aiKey; // 기기 번호 · 내 키(없으면 헤더 없이 — 테스트)

  LoadStatus status = LoadStatus.idle;
  String food = ''; // 마지막으로 찾은 음식(다듬은 글)
  String? error;
  SoolPairing? data;

  // 빨리 두 번 찾으면 앞의 응답이 늦게 올 수 있어, 마지막으로 찾은 것만 반영합니다.
  int _ticket = 0;

  Future<void> search(String input) async {
    final normalized = _normalize(input);
    if (normalized.isEmpty) return;
    final ticket = ++_ticket;
    food = normalized;
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final result = await _fetch(
        normalized,
        lang: _language.lang,
        deviceId: _aiKey?.deviceId,
        apiKey: _aiKey?.key,
      );
      if (isDisposed || ticket != _ticket) return;
      data = result;
      status = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      error = e.message;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// 오류가 난 뒤 같은 음식으로 다시 찾기
  Future<void> retry() => search(food);

  void _onLanguage() {
    if (status != LoadStatus.idle && food.isNotEmpty) search(food);
  }

  @override
  void dispose() {
    _language.removeListener(_onLanguage);
    super.dispose();
  }
}
