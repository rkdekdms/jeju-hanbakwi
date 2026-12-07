import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../experiences.dart';
import 'language_controller.dart';
import 'load_status.dart';
import 'safe_notifier.dart';

/// 경험하기 탭의 상태: 체험하는 곳 목록 불러오기(GET /experiences). 웹 hooks/useExperiences.ts 와 같은 차례입니다.
/// 곳 이름 · 소개는 서버가 언어별로 주므로, 언어를 바꾸면 새 언어로 다시 받아 옵니다.
class ExperiencesController extends ChangeNotifier with SafeNotifier {
  ExperiencesController(this._api, this._language) {
    _language.addListener(load);
  }
  final ApiClient _api;
  final LanguageController _language;

  LoadStatus status = LoadStatus.loading;
  String? error;
  ExperienceList? data;

  // 언어를 빨리 두 번 바꾸면 앞의 응답이 늦게 올 수 있어, 마지막으로 부른 것만 반영합니다.
  int _ticket = 0;

  Future<void> load() async {
    final ticket = ++_ticket;
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final result = await _api.getExperiences(lang: _language.lang);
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

  @override
  void dispose() {
    _language.removeListener(load);
    super.dispose();
  }
}
