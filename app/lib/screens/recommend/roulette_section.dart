import 'dart:math';

import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../brand.dart';
import '../../controllers/load_status.dart';
import '../../controllers/roulette_controller.dart';
import '../../roulette.dart';
import '../../theme.dart';
import '../../widgets/sool_card.dart';
import '../../widgets/state_views.dart';

/// 아무거나(룰렛): 바퀴를 돌리면 천천히 멈추고, 뽑힌 술을 이름과 카드로 보여 줍니다.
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
        Center(
          child: SizedBox(
            width: 260,
            height: 268,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                SizedBox(
                  width: 260,
                  height: 260,
                  // 바퀴는 도는 동안만 천천히 멈추는 곡선으로 돌고, 멈춘 뒤에는 가만히 있습니다.
                  child: AnimatedRotation(
                    turns: c.turns,
                    duration: spinDuration,
                    curve: const Cubic(0.12, 0.6, 0.1, 1),
                    child: const CustomPaint(painter: _WheelPainter()),
                  ),
                ),
                // 위쪽 화살표: 바퀴는 돌아도 이것은 가만히 있습니다.
                const Positioned(
                  top: 0,
                  child: Icon(
                    Icons.arrow_drop_down,
                    size: 52,
                    color: AppColors.amber,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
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
          Text(
            c.result!.name,
            textAlign: TextAlign.center,
            style: AppText.heroTitle.copyWith(
              fontSize: 24,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 16),
          SoolCard(sool: c.result!, all: c.items),
        ],
      ],
    );
  }
}

/// 룰렛 바퀴 그림: 감귤빛과 어두운 조각이 번갈아 놓이고, 가장자리에 전구, 가운데에 손잡이.
class _WheelPainter extends CustomPainter {
  const _WheelPainter();
  static const _slices = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: r);
    final sweep = 2 * pi / _slices;

    // 바깥 테두리
    canvas.drawCircle(center, r + 2, Paint()..color = AppColors.nightRaised);
    for (var i = 0; i < _slices; i++) {
      canvas.drawArc(
        rect,
        -pi / 2 + i * sweep,
        sweep,
        true,
        Paint()
          ..color = i.isEven
              ? AppColors.amber.withValues(alpha: 0.8)
              : AppColors.nightCard,
      );
      canvas.drawArc(
        rect,
        -pi / 2 + i * sweep,
        sweep,
        true,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.night,
      );
    }
    canvas.drawCircle(
      center,
      r + 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.amber,
    );
    // 가장자리 전구
    for (var i = 0; i < _slices * 2; i++) {
      final a = -pi / 2 + i * sweep / 2;
      canvas.drawCircle(
        center + Offset(cos(a), sin(a)) * (r - 8),
        3,
        Paint()..color = AppColors.ivory,
      );
    }
    // 가운데 손잡이
    canvas.drawCircle(center, 20, Paint()..color = AppColors.night);
    canvas.drawCircle(
      center,
      20,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.amber,
    );
    canvas.drawCircle(center, 6, Paint()..color = AppColors.amber);
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) => false;
}
