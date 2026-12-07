import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../brand.dart';
import '../../controllers/load_status.dart';
import '../../controllers/roulette_controller.dart';
import '../../theme.dart';
import '../../widgets/sool_card.dart';
import '../../widgets/state_views.dart';

/// 아무거나(룰렛): 버튼을 누르면 술 이름이 빠르게 바뀌다 천천히 멈추고, 멈춘 술을 카드로 보여 줍니다.
/// 술 목록은 처음 이 방법을 고를 때 한 번만 받습니다(다른 방법을 쓰는 사람은 서버를 부르지 않음).
class RouletteSection extends StatefulWidget {
  const RouletteSection({super.key, required this.controller});
  final RouletteController controller;

  @override
  State<RouletteSection> createState() => _RouletteSectionState();
}

class _RouletteSectionState extends State<RouletteSection> {
  @override
  void initState() {
    super.initState();
    if (widget.controller.status == LoadStatus.idle) widget.controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = context.strings;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.rouletteLead, style: AppText.lead),
            const SizedBox(height: 24),
            switch (c.status) {
              LoadStatus.idle ||
              LoadStatus.loading => LoadingBox(message: s.rouletteLoading),
              LoadStatus.error => ErrorBox(
                message: s.errorMessage(c.error ?? ''),
                onRetry: c.load,
              ),
              LoadStatus.ready =>
                c.items.isEmpty
                    ? NoticeBox(message: s.rouletteEmpty)
                    : _wheel(c, s),
            },
          ],
        );
      },
    );
  }

  Widget _wheel(RouletteController c, Strings s) {
    final done = c.result != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 돌아가는 이름 칸. 멈추면 감귤빛 테두리로 "골라졌다"를 알립니다.
        Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? AppColors.amber.withValues(alpha: 0.14) : null,
            border: Border.all(
              color: done ? AppColors.amber : AppColors.nightLine,
              width: done ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(AppRadius.soft),
          ),
          child: Text(
            c.shown?.name ?? '?',
            textAlign: TextAlign.center,
            style: AppText.heroTitle.copyWith(
              fontSize: 24,
              color: done ? AppColors.amber : AppColors.ivory,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: c.spinning ? null : c.spin,
          child: Text(
            c.spinning
                ? s.rouletteSpinning
                : (done ? s.rouletteAgain : s.rouletteSpin),
          ),
        ),
        if (done) ...[
          const SizedBox(height: 24),
          SoolCard(sool: c.result!, all: c.items),
        ],
      ],
    );
  }
}
