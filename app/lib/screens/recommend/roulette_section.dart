import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../brand.dart';
import '../../controllers/load_status.dart';
import '../../controllers/roulette_controller.dart';
import '../../theme.dart';
import '../../widgets/sool_card.dart';
import '../../widgets/state_views.dart';

/// 아무거나(술병 뽑기): 카드 속 술 이름이 빠르게 넘어가다 천천히 멈추고, 뽑힌 술을 카드로 보여 줍니다.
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
                    : _deck(c, s),
            },
          ],
        );
      },
    );
  }

  Widget _deck(RouletteController c, Strings s) {
    final done = c.result != null;
    final shown = c.shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 카드 더미: 뒤에 비스듬한 카드 두 장을 깔아 "뽑는" 느낌을 냅니다. 멈추면 감귤빛 테두리와 빛이 생깁니다.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
              child: Stack(
                children: [
                  Positioned.fill(
                    left: 24,
                    right: 24,
                    top: 16,
                    bottom: -4,
                    child: Transform.rotate(
                      angle: -0.05,
                      child: _plate(AppColors.nightRaised),
                    ),
                  ),
                  Positioned.fill(
                    left: 12,
                    right: 12,
                    top: 12,
                    bottom: 0,
                    child: Transform.rotate(
                      angle: 0.035,
                      child: _plate(AppColors.nightCard),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    constraints: const BoxConstraints(minHeight: 176),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.nightCard,
                      border: Border.all(
                        color: done ? AppColors.amber : AppColors.nightLine,
                        width: done ? 1.5 : 1,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.soft),
                      boxShadow: done
                          ? [
                              BoxShadow(
                                color: AppColors.amber.withValues(alpha: 0.35),
                                blurRadius: 32,
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_bar,
                          size: 44,
                          color: done || c.spinning
                              ? AppColors.amber
                              : AppColors.ash,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          shown?.name ?? '?',
                          textAlign: TextAlign.center,
                          style: AppText.heroTitle.copyWith(
                            fontSize: 24,
                            color: done ? AppColors.amber : AppColors.ivory,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          shown == null ? ' ' : s.kindName(shown.kind),
                          style: AppText.small,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton(
            onPressed: c.spinning ? null : c.spin,
            child: Text(
              c.spinning
                  ? s.rouletteSpinning
                  : (done ? s.rouletteAgain : s.rouletteSpin),
            ),
          ),
        ),
        if (done) ...[
          const SizedBox(height: 28),
          SoolCard(sool: c.result!, all: c.items),
        ],
      ],
    );
  }

  Widget _plate(Color color) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: AppColors.nightLine),
      borderRadius: BorderRadius.circular(AppRadius.soft),
    ),
  );
}
