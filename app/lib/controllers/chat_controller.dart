import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import 'ai_key_controller.dart';
import 'language_controller.dart';
import 'safe_notifier.dart';

/// 술 안내 챗봇: 대화 목록 · 답 기다리는 중 · 오류 · AI 남은 횟수. 보내면 서버(POST /sools/chat)에 묻습니다.
/// 웹 hooks/useChat.ts 와 같은 차례입니다.
class ChatController extends ChangeNotifier with SafeNotifier {
  ChatController(this._api, this._language, [this._aiKey]);
  final ApiClient _api;
  final LanguageController _language;
  final AiKeyController? _aiKey; // 기기 번호 · 내 키(없으면 헤더 없이 — 테스트)

  List<ChatMessage> messages = const [];
  bool loading = false;
  String? error;
  AiQuota? quota;

  // 새 대화를 시작한 뒤 늦게 온 답은 버리려고 번호를 셉니다.
  int _ticket = 0;

  /// 질문을 대화에 더하고 묻습니다. 빈 글이거나 기다리는 중이면 아무것도 하지 않고 false.
  bool send(String input) {
    final text = normalizeChatText(input);
    if (text.isEmpty || loading) return false;
    _ask([...messages, ChatMessage(role: 'user', text: text)]);
    return true;
  }

  /// 오류 뒤 · 키를 넣은 뒤: 마지막 질문을 다시 묻습니다(그 뒤의 답은 지우고).
  void retry() {
    final lastUser = messages.lastIndexWhere((m) => m.isUser);
    if (lastUser < 0 || loading) return;
    _ask(messages.sublist(0, lastUser + 1));
  }

  void reset() {
    _ticket++;
    messages = const [];
    loading = false;
    error = null;
    notifyListeners();
  }

  Future<void> _ask(List<ChatMessage> history) async {
    final ticket = ++_ticket;
    messages = history;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final reply = await _api.postChat(
        historyForServer(history),
        lang: _language.lang,
        deviceId: _aiKey?.deviceId,
        apiKey: _aiKey?.key,
      );
      if (isDisposed || ticket != _ticket) return;
      messages = [...history, ChatMessage(role: 'bot', text: reply.reply, sools: reply.sools)];
      quota = reply.quota;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }
}
