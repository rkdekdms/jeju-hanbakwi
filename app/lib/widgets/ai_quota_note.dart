import 'package:flutter/material.dart';

import '../ai_key.dart';
import '../app_scope.dart';
import '../models/sool.dart';
import '../theme.dart';
import 'links.dart';
import 'night_chip.dart';

/// 음식 추천 결과 아래 · 챗봇 안: AI 추천을 몇 번 더 쓸 수 있는지, 무료를 다 썼으면 내 Gemini API 키를 넣는 칸.
/// 웹 AiQuotaNote.tsx 와 같은 차례입니다. 규칙은 서버가 정하고, 키는 이 기기에만 저장합니다(AiKeyController).
class AiQuotaNote extends StatefulWidget {
  const AiQuotaNote({super.key, required this.quota, required this.onRetry, this.freeText});
  final AiQuota quota;

  /// 남은 무료 횟수 글을 바꿀 때(챗봇은 "하루 N번"이라 음식 추천과 글이 다름)
  final String Function(int left, int total)? freeText;

  /// 키를 저장한 뒤 같은 음식을 그 키로 다시 찾습니다.
  final VoidCallback onRetry;

  @override
  State<AiQuotaNote> createState() => _AiQuotaNoteState();
}

class _AiQuotaNoteState extends State<AiQuotaNote> {
  final _input = TextEditingController();
  bool _badShape = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final aiKey = AppScope.of(context).aiKey;
    if (!await aiKey.save(_input.text)) {
      setState(() => _badShape = true);
      return;
    }
    _input.clear();
    setState(() => _badShape = false);
    widget.onRetry();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final aiKey = AppScope.of(context).aiKey;
    final state = quotaState(widget.quota);
    final message = switch (state) {
      QuotaState.free => (widget.freeText ?? s.aiFreeLeft)(widget.quota.freeLeft, widget.quota.freeTotal),
      QuotaState.ownKey => s.aiOwnKey,
      QuotaState.used => s.aiUsed,
      QuotaState.limited => s.aiLimited,
      QuotaState.keyError => s.aiKeyError,
    };

    return ListenableBuilder(
      listenable: aiKey,
      builder: (context, _) {
        final key = aiKey.key;
        // 무료가 남아 있고 키도 없으면 입력칸은 숨겨 화면을 짧게 둡니다.
        final showPanel = state != QuotaState.free || key != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: state == QuotaState.keyError ? const TextStyle(color: AppColors.amber) : AppText.small,
            ),
            if (showPanel) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.nightCard,
                  border: Border.all(color: AppColors.nightLine),
                  borderRadius: BorderRadius.circular(AppRadius.soft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.aiKeyTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    if (key != null)
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(s.aiKeySaved(maskKey(key)), style: const TextStyle(color: AppColors.ivoryMuted)),
                          NightChip(label: s.aiKeyClear, selected: false, onTap: aiKey.clear),
                        ],
                      )
                    else ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _input,
                              obscureText: true, // 어깨 너머로 키가 보이지 않게
                              autocorrect: false,
                              enableSuggestions: false,
                              decoration: InputDecoration(labelText: s.aiKeyLabel, hintText: s.aiKeyPlaceholder),
                              onChanged: (_) => _badShape ? setState(() => _badShape = false) : null,
                              onSubmitted: (_) => _save(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(onPressed: _save, child: Text(s.aiKeySave)),
                        ],
                      ),
                      if (_badShape) ...[
                        const SizedBox(height: 8),
                        Text(s.aiKeyBadShape, style: const TextStyle(color: AppColors.amber, fontSize: 13)),
                      ],
                      const SizedBox(height: 8),
                      Text(s.aiKeyHelp, style: AppText.small),
                      LinkText(s.aiKeyHelpLink, url: aiKeyHelpUrl, fontSize: 13),
                    ],
                    const SizedBox(height: 8),
                    Text(s.aiKeyPrivacy, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
