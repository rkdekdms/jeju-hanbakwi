import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../controllers/chat_controller.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import '../theme.dart';
import '../widgets/ai_quota_note.dart';
import '../widgets/night_chip.dart';

/// 술 안내 챗봇 화면. 홈의 "술 상담" 단추로 엽니다(웹 ChatBot.tsx 와 같은 차례).
/// 답을 만드는 일은 서버(POST /sools/chat)가 하고, 화면은 대화 · 함께 온 술 · 기다리는 중 · 오류 · AI 남은 횟수만 그립니다.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ChatController? _chat;
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _chat ??= ChatController(scope.api, scope.language, scope.aiKey)..addListener(_toBottom);
  }

  @override
  void dispose() {
    _chat?.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // 새 말이 오면 맨 아래로 내립니다(그린 뒤에 길이를 알 수 있어 다음 프레임에).
  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _send([String? text]) {
    if (_chat!.send(text ?? _input.text) && text == null) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final chat = _chat!;
    return ListenableBuilder(
      listenable: chat,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(s.chatTitle),
          actions: [if (chat.messages.isNotEmpty) TextButton(onPressed: chat.reset, child: Text(s.chatReset))],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                // 대화는 길지 않아(최대 수십 줄) 한 번에 다 그립니다. 그래야 맨 아래 위치를 정확히 알아 내려갈 수 있습니다.
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Bubble(text: s.chatGreeting, mine: false),
                      if (chat.messages.isEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final example in s.chatExamples)
                              NightChip(label: example, selected: false, onTap: () => _send(example)),
                          ],
                        ),
                      for (final message in chat.messages) _MessageView(message: message),
                      if (chat.loading) _Bubble(text: s.chatLoading, mine: false, muted: true),
                      if (chat.error != null) ...[
                        _Bubble(text: s.errorMessage(chat.error!), mine: false, alert: true),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton(onPressed: chat.retry, child: Text(s.soolRetry)),
                        ),
                      ],
                      if (chat.quota != null && !chat.loading)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: AiQuotaNote(quota: chat.quota!, onRetry: chat.retry, freeText: s.chatFreeLeft),
                        ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.nightLine)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            textInputAction: TextInputAction.send,
                            inputFormatters: [LengthLimitingTextInputFormatter(maxChatText)],
                            onSubmitted: (_) => _send(),
                            decoration: InputDecoration(hintText: s.chatPlaceholder),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ListenableBuilder(
                          listenable: _input,
                          builder: (context, _) => FilledButton(
                            onPressed: normalizeChatText(_input.text).isEmpty || chat.loading ? null : _send,
                            child: Text(s.chatSend),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(s.chatNotice, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 말풍선. 사용자 말은 오른쪽 감귤빛, 챗봇 말은 왼쪽.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine, this.muted = false, this.alert = false});
  final String text;
  final bool mine;
  final bool muted;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.amber : AppColors.nightRaised,
          border: alert ? Border.all(color: AppColors.amber) : null,
          borderRadius: BorderRadius.circular(AppRadius.soft),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: mine ? AppColors.night : (muted ? AppColors.ash : (alert ? AppColors.amber : AppColors.ivory)),
          ),
        ),
      ),
    );
  }
}

/// 대화 한 줄 + 챗봇 답에 붙은 술(이름 · 주종 · 도수 · 양조장).
class _MessageView extends StatelessWidget {
  const _MessageView({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Bubble(text: message.text, mine: message.isUser),
        for (final sool in message.sools)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.nightLine),
              borderRadius: BorderRadius.circular(AppRadius.soft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sool.name,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.amber),
                ),
                Text(
                  [
                    s.kindName(sool.kind),
                    formatSpec(sool.abv, sool.volumeMl),
                    sool.brewery,
                  ].where((t) => t.isNotEmpty).join(' · '),
                  style: const TextStyle(fontSize: 12, color: AppColors.ash),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
