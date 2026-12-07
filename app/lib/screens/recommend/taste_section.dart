import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../brand.dart';
import '../../controllers/load_status.dart';
import '../../controllers/taste_controller.dart';
import '../../theme.dart';
import '../../widgets/night_chip.dart';
import '../../widgets/state_views.dart';
import 'pick_cards.dart';

/// 나에게 맞는 제주 술(취향 추천): 질문 세 개(도수 · 맛 · 재료)를 고르고 "추천 받기"
/// → 서버가 고른 술을 이유와 함께 카드로 보여 줍니다.
class TasteSection extends StatelessWidget {
  const TasteSection({super.key, required this.controller});
  final TasteController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = context.strings;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 방법 타일이 이름을 보여 주므로 큰 제목 없이 한 줄 설명만 보여 줍니다.
          Text(s.tasteLead, style: AppText.lead),
          const SizedBox(height: 24),
          for (final (i, q) in s.tasteQuestions.indexed) ...[
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${i + 1}  ',
                    style: const TextStyle(color: AppColors.amber),
                  ),
                  TextSpan(text: q.question),
                ],
              ),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in q.options)
                  NightChip(
                    label: o.label,
                    hint: o.hint,
                    selected: c.picked[q.key] == o.value,
                    onTap: () => c.choose(q.key, o.value),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: c.ready && c.status != LoadStatus.loading
                    ? c.submit
                    : null,
                child: Text(s.tasteButton),
              ),
              if (c.touched)
                NightChip(label: s.tasteReset, selected: false, onTap: c.reset),
              if (!c.ready) Text(s.tasteNeedAll, style: AppText.small),
            ],
          ),
          const SizedBox(height: 24),
          _result(c, s) ?? const SizedBox.shrink(),
        ],
      ),
    );
  }

  /// 고르는 중(idle)에는 아무것도 그리지 않습니다(웹과 같음).
  Widget? _result(TasteController c, Strings s) {
    switch (c.status) {
      case LoadStatus.idle:
        return null;
      case LoadStatus.loading:
        return LoadingBox(message: s.tasteLoading);
      case LoadStatus.error:
        return ErrorBox(
          message: s.errorMessage(c.error ?? ''),
          onRetry: c.submit,
        );
      case LoadStatus.ready:
        final data = c.data!;
        if (data.total == 0 || data.items.isEmpty)
          return NoticeBox(message: s.tasteEmpty);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.tasteResult(data.total),
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.amber,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(s.tasteNote, style: AppText.small),
            const SizedBox(height: 20),
            PickCards(
              picks: [
                for (final p in data.items)
                  (sool: p.sool, note: s.tastePick(p.reasons)),
              ],
            ),
          ],
        );
    }
  }
}
