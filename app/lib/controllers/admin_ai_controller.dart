import 'package:flutter/foundation.dart';

import '../admin_ai.dart';
import '../api/api_client.dart';
import 'admin_controller.dart';
import 'safe_notifier.dart';

/// 관리자 모드 > AI 비서: 말 보내기(plan) → 확인 → 반영(apply)의 상태. 웹 hooks/useAdminAi.ts 와 같은 차례입니다.
/// 비밀번호와 "비밀번호가 틀리면 나가기"는 AdminController 가 맡고, 여기서는 빌려 씁니다.
class AdminAiController extends ChangeNotifier with SafeNotifier {
  AdminAiController(this._api, this._admin);
  final ApiClient _api;
  final AdminController _admin;

  bool busy = false;
  AiPlan? plan;
  List<AiResult>? results;
  String? error;

  Future<void> ask(String message) async {
    final password = _admin.password;
    if (password == null || message.trim().isEmpty || busy) return;
    busy = true;
    error = null;
    results = null;
    notifyListeners();
    try {
      final next = await _api.adminAiPlan(password, message.trim());
      if (isDisposed) return;
      plan = next;
    } on ApiException catch (e) {
      if (isDisposed) return;
      plan = null;
      error = e.message;
      _admin.handleError(e);
    }
    busy = false;
    notifyListeners();
  }

  /// 확인한 일(오류 없는 것)만 보냅니다. 서버가 같은 검사를 다시 합니다.
  Future<void> apply() async {
    final password = _admin.password;
    final current = plan;
    if (password == null || current == null || busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final done = await _api.adminAiApply(
        password,
        applicable(current.actions),
      );
      if (isDisposed) return;
      results = done;
      plan = null;
      // 술 · 체험 목록이 바뀌었으니 다음에 열 때 다시 불러오게 합니다.
      _admin.reload();
    } on ApiException catch (e) {
      if (isDisposed) return;
      error = e.message;
      _admin.handleError(e);
    }
    busy = false;
    notifyListeners();
  }

  void discard() {
    plan = null;
    notifyListeners();
  }
}
