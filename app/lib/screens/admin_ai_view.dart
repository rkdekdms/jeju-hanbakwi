import 'package:flutter/material.dart';

import '../admin_ai.dart';
import '../brand.dart';
import '../controllers/admin_ai_controller.dart';
import '../theme.dart';

/// 관리자 모드 > AI 비서 탭의 내용: 입력창 → 계획 확인 → 반영 결과. 웹 AdminAi.tsx 와 같은 차례입니다.
/// 서버 일은 [AdminAiController] 가 하고, 여기서는 그리기만 합니다.
List<Widget> adminAiChildren({
  required AdminAiController c,
  required TextEditingController text,
}) {
  final ready = c.plan == null
      ? const <AiAction>[]
      : applicable(c.plan!.actions);
  return [
    const Text(AdminAiText.lead, style: AppText.lead),
    const SizedBox(height: 16),
    TextField(
      key: const ValueKey('ai-text'),
      controller: text,
      minLines: 4,
      maxLines: 8,
      maxLength: 2000,
      decoration: const InputDecoration(
        labelText: AdminAiText.label,
        hintText: AdminAiText.placeholder,
      ),
    ),
    const SizedBox(height: 8),
    FilledButton(
      onPressed: c.busy ? null : () => c.ask(text.text),
      child: Text(
        c.busy && c.plan == null ? AdminAiText.thinking : AdminAiText.send,
      ),
    ),
    if (c.error != null) ...[
      const SizedBox(height: 12),
      Text(c.error!, style: const TextStyle(color: AppColors.amber)),
    ],
    if (c.plan != null) ...[
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.nightLine),
          borderRadius: BorderRadius.circular(AppRadius.soft),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (c.plan!.reply.isNotEmpty)
              Text(
                c.plan!.reply,
                style: const TextStyle(color: AppColors.ivory),
              ),
            if (c.plan!.actions.isEmpty)
              const Text(AdminAiText.nothing, style: AppText.small),
            for (final a in c.plan!.actions) _actionCard(a),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: ready.isEmpty || c.busy ? null : c.apply,
                  child: Text(
                    c.busy
                        ? AdminAiText.applying
                        : AdminAiText.apply(ready.length),
                  ),
                ),
                OutlinedButton(
                  onPressed: c.discard,
                  child: const Text(AdminAiText.discard),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
    if (c.results != null) ...[
      const SizedBox(height: 16),
      for (final r in c.results!)
        Text(
          '${r.ok ? '✓' : '✗'} ${r.label}${r.detail.isEmpty ? '' : ' — ${r.detail}'}',
          style: TextStyle(color: r.ok ? AppColors.ivory : AppColors.amber),
        ),
      const SizedBox(height: 4),
      const Text(AdminAiText.doneNote, style: AppText.small),
    ],
  ];
}

Widget _actionCard(AiAction a) => Container(
  width: double.infinity,
  margin: const EdgeInsets.only(top: 12),
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    border: Border.all(color: AppColors.nightLine),
    borderRadius: BorderRadius.circular(AppRadius.soft),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        opLabel(a.op),
        style: const TextStyle(fontSize: 12, color: AppColors.amber),
      ),
      Text(
        a.label,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.ivory,
        ),
      ),
      for (final line in fieldLines(a.fields)) Text(line, style: AppText.small),
      if (a.error.isNotEmpty)
        Text(
          '⚠ ${a.error} (반영하지 않아요)',
          style: const TextStyle(fontSize: 13, color: AppColors.amber),
        ),
    ],
  ),
);
