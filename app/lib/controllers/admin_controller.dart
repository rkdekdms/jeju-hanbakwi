import 'package:flutter/foundation.dart';

import '../admin_form.dart';
import '../api/api_client.dart';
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
    listStatus = LoadStatus.idle;
    notifyListeners();
  }

  /// 찾기. 빨리 여러 번 바꾸면 마지막 것만 반영합니다.
  Future<void> search(String query, String newStatus) async {
    final password = _password;
    if (password == null) return;
    final ticket = ++_ticket;
    q = query;
    status = newStatus;
    listStatus = LoadStatus.loading;
    listError = null;
    notifyListeners();
    try {
      final result = await _api.adminListSools(password, q: q, status: status);
      if (isDisposed || ticket != _ticket) return;
      items = result;
      listStatus = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      _handle(e);
      listError = e.message;
      listStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> reload() => search(q, status);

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
