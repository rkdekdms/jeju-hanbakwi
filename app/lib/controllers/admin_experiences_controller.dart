import 'package:flutter/foundation.dart';

import '../admin_experience_form.dart';
import '../api/api_client.dart';
import 'admin_controller.dart';
import '../paging.dart';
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

  /// 찾은 전체 수 · 다음 쪽 커서(마지막 쪽이면 null). "더 보기"는 loadMore.
  int total = 0;
  String? nextCursor;
  bool get hasMore => nextCursor != null;
  bool moreLoading = false;
  String? moreError;

  int _ticket = 0;

  /// 찾기(첫 쪽). 빨리 여러 번 바꾸면 마지막 것만 반영합니다. limit 은 다시 불러올 때만 늘립니다.
  Future<void> search(String query, String newStatus, {int limit = pageSize}) async {
    final password = _admin.password;
    if (password == null) return;
    final ticket = ++_ticket;
    q = query;
    status = newStatus;
    listStatus = LoadStatus.loading;
    listError = null;
    moreError = null;
    notifyListeners();
    try {
      final page = await _api.adminListExperiences(password, q: q, status: status, limit: limit);
      if (isDisposed || ticket != _ticket) return;
      items = page.items;
      total = page.total;
      nextCursor = page.nextCursor;
      listStatus = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      _admin.handleError(e);
      listError = e.message;
      listStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  /// 저장 · 숨기기 뒤: 보고 있던 만큼 다시 불러와 "더 보기"로 연 줄이 닫히지 않게 합니다.
  Future<void> reload() => search(q, status, limit: reloadLimit(items.length));

  /// 다음 쪽을 뒤에 붙입니다. 도중에 찾기가 바뀌면 늦게 온 쪽은 버립니다.
  Future<void> loadMore() async {
    final password = _admin.password;
    final cursor = nextCursor;
    if (password == null || cursor == null || moreLoading) return;
    final ticket = _ticket;
    moreLoading = true;
    moreError = null;
    notifyListeners();
    try {
      final page = await _api.adminListExperiences(password, q: q, status: status, cursor: cursor);
      if (isDisposed || ticket != _ticket) return;
      items = appendPage(items, page.items, (AdminExperience i) => i.place.slug);
      total = page.total;
      nextCursor = page.nextCursor;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      moreLoading = false;
      // 커서가 맞지 않으면(400) 처음부터 다시 찾습니다.
      if (e.statusCode == 400) return search(q, status);
      _admin.handleError(e);
      moreError = e.message;
    }
    moreLoading = false;
    notifyListeners();
  }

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
