import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import 'load_status.dart';
import 'safe_notifier.dart';

/// 나에게 맞는 제주 술: 세 질문의 답을 모으고, "추천 받기"를 누르면 서버(GET /sools/taste)에 묻습니다.
/// 상태: 고르는 중(idle) · 찾는 중 · 오류 · 결과.
class TasteController extends ChangeNotifier with SafeNotifier {
  TasteController(this._api);
  final ApiClient _api;

  final Map<String, String> picked = {}; // 질문 key → 고른 값
  LoadStatus status = LoadStatus.idle;
  String? error;
  SoolTasteResult? data;
  int _ticket = 0; // 빨리 두 번 눌러도 마지막 요청만 반영합니다

  /// 세 개를 다 골랐는지(추천 받기 버튼을 켤지)
  bool get ready => completeAnswers(picked) != null;

  /// 다시 고르기 버튼을 보여 줄지
  bool get touched => picked.isNotEmpty || status != LoadStatus.idle;

  void choose(String key, String value) {
    picked[key] = value;
    notifyListeners();
  }

  Future<void> submit() async {
    final answers = completeAnswers(picked);
    if (answers == null) return;
    final ticket = ++_ticket;
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final result = await _api.getTaste(answers);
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

  void reset() {
    _ticket++; // 찾는 중이던 응답은 버립니다
    picked.clear();
    status = LoadStatus.idle;
    error = null;
    data = null;
    notifyListeners();
  }
}
