import 'package:flutter/foundation.dart';

import '../admin_experience_form.dart';
import '../api/api_client.dart';
import 'admin_controller.dart';
import 'load_status.dart';
import 'safe_notifier.dart';

/// 관리자 모드 > 경험하기 체험: 찾기 결과 · 저장 · 숨기기. 웹 hooks/useAdminExperiences.ts 와 같은 차례입니다.
/// 비밀번호와 "비밀번호가 틀리면 나가기"는 AdminController 가 맡고, 여기서는 빌려 씁니다.
class AdminExperiencesController extends ChangeNotifier with SafeNotifier {
  AdminExperiencesController(this._api, this._admin);
  final ApiClient _api;
  final AdminController _admin;

  String q = '';
  String status = 'all'; // all · visible · hidden
  LoadStatus listStatus = LoadStatus.idle;
  String? listError;
  List<AdminExperience> items = const [];

  int _ticket = 0;

  /// 찾기. 빨리 여러 번 바꾸면 마지막 것만 반영합니다.
  Future<void> search(String query, String newStatus) async {
    final password = _admin.password;
    if (password == null) return;
    final ticket = ++_ticket;
    q = query;
    status = newStatus;
    listStatus = LoadStatus.loading;
    listError = null;
    notifyListeners();
    try {
      final result = await _api.adminListExperiences(password, q: q, status: status);
      if (isDisposed || ticket != _ticket) return;
      items = result;
      listStatus = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      _admin.handleError(e);
      listError = e.message;
      listStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> reload() => search(q, status);

  /// 넣기(slug 없음) · 고치기. 성공하면 목록을 다시 불러오고 null, 실패하면 오류 글.
  Future<String?> save(Map<String, dynamic> input, {String? slug}) =>
      _write((password) => _api.adminSaveExperience(password, input, slug: slug));

  Future<String?> setHidden(String slug, {required bool hidden}) =>
      _write((password) => _api.adminSetExperienceHidden(password, slug, hidden: hidden));

  Future<String?> _write(Future<Object?> Function(String password) action) async {
    final password = _admin.password;
    if (password == null) return null;
    try {
      await action(password);
      await reload();
      return null;
    } on ApiException catch (e) {
      _admin.handleError(e);
      return e.message;
    }
  }
}
