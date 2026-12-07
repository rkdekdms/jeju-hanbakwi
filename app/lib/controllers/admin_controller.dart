import 'package:flutter/foundation.dart';

import '../admin_form.dart';
import '../api/api_client.dart';
import '../paging.dart';
import 'load_status.dart';
import 'safe_notifier.dart';

/// 관리자 모드: 비밀번호 · 술 찾기 결과 · 저장 · 숨기기. 웹 hooks/useAdmin.ts 와 같은 차례입니다.
/// 비밀번호는 이 컨트롤러(메모리)에만 둡니다. 관리자 화면을 닫으면 사라져 휴대폰에 남지 않습니다.
class AdminController extends ChangeNotifier with SafeNotifier {
  AdminController(this._api);
  final ApiClient _api;

  String? _password;
  bool get loggedIn => _password != null;

  /// 체험 관리(AdminExperiencesController)도 같은 비밀번호를 씁니다.
  String? get password => _password;

  bool checking = false;
  String? loginError;

  String q = '';
  String status = 'all'; // all · visible · hidden
  LoadStatus listStatus = LoadStatus.idle;
  String? listError;
  List<AdminSool> items = const [];

  /// 찾은 전체 수 · 다음 쪽 커서(마지막 쪽이면 null). "더 보기"는 loadMore.
  int total = 0;
  String? nextCursor;
  bool get hasMore => nextCursor != null;
  bool moreLoading = false;
  String? moreError;

  int _ticket = 0;

  Future<void> login(String input) async {
    final value = input.trim();
    if (value.isEmpty || checking) return;
    checking = true;
    loginError = null;
    notifyListeners();
    try {
      await _api.adminCheck(value);
      if (isDisposed) return;
      _password = value;
      checking = false;
      notifyListeners();
      await search(q, status);
    } on ApiException catch (e) {
      if (isDisposed) return;
      loginError = e.message;
      checking = false;
      notifyListeners();
    }
  }

  void logout() {
    _ticket++;
    _password = null;
    items = const [];
    nextCursor = null;
    moreLoading = false;
    listStatus = LoadStatus.idle;
    notifyListeners();
  }

  /// 찾기(첫 쪽). 빨리 여러 번 바꾸면 마지막 것만 반영합니다. limit 은 다시 불러올 때만 늘립니다.
  Future<void> search(String query, String newStatus, {int limit = pageSize}) async {
    final password = _password;
    if (password == null) return;
    final ticket = ++_ticket;
    q = query;
    status = newStatus;
    listStatus = LoadStatus.loading;
    listError = null;
    moreError = null;
    notifyListeners();
    try {
      final page = await _api.adminListSools(password, q: q, status: status, limit: limit);
      if (isDisposed || ticket != _ticket) return;
      items = page.items;
      total = page.total;
      nextCursor = page.nextCursor;
      listStatus = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      _handle(e);
      listError = e.message;
      listStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  /// 저장 · 숨기기 뒤: 보고 있던 만큼 다시 불러와 "더 보기"로 연 줄이 닫히지 않게 합니다.
  Future<void> reload() => search(q, status, limit: reloadLimit(items.length));

  /// 다음 쪽을 뒤에 붙입니다. 도중에 찾기가 바뀌면 늦게 온 쪽은 버립니다.
  Future<void> loadMore() async {
    final password = _password;
    final cursor = nextCursor;
    if (password == null || cursor == null || moreLoading) return;
    final ticket = _ticket;
    moreLoading = true;
    moreError = null;
    notifyListeners();
    try {
      final page = await _api.adminListSools(password, q: q, status: status, cursor: cursor);
      if (isDisposed || ticket != _ticket) return;
      items = appendPage(items, page.items, (AdminSool i) => i.sool.id);
      total = page.total;
      nextCursor = page.nextCursor;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      moreLoading = false;
      // 커서가 맞지 않으면(400) 처음부터 다시 찾습니다.
      if (e.statusCode == 400) return search(q, status);
      _handle(e);
      moreError = e.message;
    }
    moreLoading = false;
    notifyListeners();
  }

  /// 넣기(id 없음) · 고치기. 성공하면 목록을 다시 불러오고 null, 실패하면 오류 글.
  Future<String?> save(Map<String, dynamic> input, {String? id}) =>
      _write((password) => _api.adminSaveSool(password, input, id: id));

  Future<String?> setHidden(String id, {required bool hidden}) =>
      _write((password) => _api.adminSetHidden(password, id, hidden: hidden));

  Future<String?> _write(Future<Object?> Function(String password) action) async {
    final password = _password;
    if (password == null) return null;
    try {
      await action(password);
      await reload();
      return null;
    } on ApiException catch (e) {
      _handle(e);
      return e.message;
    }
  }

  /// 비밀번호가 틀렸다는 답(401)이 오면 나가게 합니다(서버에서 비밀번호를 바꾼 경우 등).
  void handleError(ApiException e) => _handle(e);

  void _handle(ApiException e) {
    if (e.statusCode == 401) {
      _password = null;
      notifyListeners();
    }
  }
}
