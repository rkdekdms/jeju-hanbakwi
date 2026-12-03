import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../cocktail_mix.dart';
import '../../cocktails.dart';
import '../../theme.dart';
import '../../widgets/night_chip.dart';
import 'cocktail_section.dart';

/// 홈 칵테일 조합 놀이(웹 CocktailMixer 와 같은 내용): 술 · 섞을 것 · 마무리를 하나씩 고르면 잔 그림 색이 바뀌고,
/// 세 개를 다 고르면 결과 카드가 나옵니다. 계산은 cocktail_mix.dart 의 순수 함수가 하고, 여기서는 고른 것만 기억합니다.
/// AI 를 쓰지 않고 정해 둔 6가지 배합만 정답이라 서버도 부르지 않습니다.
class CocktailMixer extends StatefulWidget {
  const CocktailMixer({super.key});

  @override
  State<CocktailMixer> createState() => _CocktailMixerState();
}

class _CocktailMixerState extends State<CocktailMixer> {
  var _pick = const MixPick();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final items = cocktailsOf(s.lang);
    final result = mixResult(_pick, items);
    final chips = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ChipRow(s.mixStepSool, [
          for (final c in items)
            NightChip(
              label: c.soolName.split(' · ').first,
              selected: _pick.soolId == c.soolId,
              onTap: () => setState(() => _pick = _pick.toggleSool(c.soolId)),
            ),
        ]),
        _ChipRow(s.mixStepMixer, [
          for (final m in Mixer.values)
            NightChip(
              label: s.mixMixer(m),
              selected: _pick.mixer == m,
              onTap: () => setState(() => _pick = _pick.toggleMixer(m)),
            ),
        ]),
        _ChipRow(s.mixStepFinish, [
          for (final f in Finish.values)
            NightChip(
              label: s.mixFinish(f),
              selected: _pick.finish == f,
              onTap: () => setState(() => _pick = _pick.toggleFinish(f)),
            ),
        ]),
      ],
    );
    final glass = Semantics(
      label: s.mixGlass,
      image: true,
      child: CustomPaint(size: const Size(120, 170), painter: _GlassPainter(glassLook(_pick))),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.mixTitle, style: AppText.section),
            const SizedBox(height: 4),
            Text(s.mixLead, style: AppText.small),
            const SizedBox(height: 16),
            // 좁은 화면(휴대폰)은 잔 위 · 칩 아래, 넓으면 잔 왼쪽 · 칩 오른쪽
            LayoutBuilder(
              builder: (context, c) => c.maxWidth >= 560
                  ? Row(
                      children: [
                        glass,
                        const SizedBox(width: 24),
                        Expanded(child: chips),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(child: glass),
                        const SizedBox(height: 12),
                        chips,
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            if (result == null)
              Text(s.mixWaiting, style: AppText.small)
            else ...[
              Text(
                result.matched ? s.mixDone(result.cocktail.name) : s.mixNear(result.cocktail.name),
                style: AppText.section.copyWith(
                  fontSize: 19,
                  color: result.matched ? AppColors.amber : AppColors.ivory,
                ),
              ),
              const SizedBox(height: 12),
              CocktailCard(result.cocktail),
              const SizedBox(height: 12),
              NightChip(label: s.mixReset, selected: false, onTap: () => setState(() => _pick = const MixPick())),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow(this.label, this.chips);
  final String label;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ivoryMuted),
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      ),
    );
  }
}

Color _colorOf(DrinkColor c) => switch (c) {
  DrinkColor.clear => AppColors.drinkClear,
  DrinkColor.citrus => AppColors.drinkCitrus,
  DrinkColor.milk => AppColors.drinkMilk,
  DrinkColor.coffee => AppColors.drinkCoffee,
  DrinkColor.sunset => AppColors.drinkSunset,
};

/// 단순한 하이볼 잔 그림(웹 SVG 와 같은 좌표, 120 × 170). 채운 높이 · 색은 glassLook 이 정합니다.
class _GlassPainter extends CustomPainter {
  _GlassPainter(this.look);
  final GlassLook look;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 170);
    final inside = Path()
      ..moveTo(22, 30)
      ..lineTo(98, 30)
      ..lineTo(88, 150)
      ..lineTo(32, 150)
      ..close();
    canvas.save();
    canvas.clipPath(inside);
    final liquid = look.liquid;
    if (liquid != null) {
      final top = 150 - 120 * look.level;
      canvas.drawRect(Rect.fromLTRB(0, top, 120, 150), Paint()..color = _colorOf(liquid).withValues(alpha: 0.8));
      final bottom = look.bottom;
      if (bottom != null) canvas.drawRect(const Rect.fromLTRB(0, 118, 120, 150), Paint()..color = _colorOf(bottom));
      // 얼음 두 조각
      final iceFill = Paint()..color = AppColors.ivory.withValues(alpha: 0.3);
      final iceLine = Paint()
        ..color = AppColors.ivory.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (final r in [
        RRect.fromLTRBR(40, (top + 4).clamp(60, 150), 58, (top + 4).clamp(60, 150) + 18, const Radius.circular(3)),
        RRect.fromLTRBR(62, (top + 14).clamp(72, 150), 80, (top + 14).clamp(72, 150) + 18, const Radius.circular(3)),
      ]) {
        canvas.drawRRect(r, iceFill);
        canvas.drawRRect(r, iceLine);
      }
    }
    canvas.restore();
    // 잔 테두리
    final rim = Path()
      ..moveTo(20, 28)
      ..lineTo(100, 28)
      ..lineTo(89, 152)
      ..lineTo(31, 152)
      ..close();
    canvas.drawPath(
      rim,
      Paint()
        ..color = AppColors.ivoryMuted
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    _paintGarnish(canvas);
  }

  /// 잔 위 장식: 레몬 · 귤은 잔 테두리에 꽂은 동그란 조각, 꿀은 테두리에서 흐르는 방울.
  void _paintGarnish(Canvas canvas) {
    final g = look.garnish;
    if (g == Finish.lemon || g == Finish.tangerine) {
      const center = Offset(96, 26);
      canvas.drawCircle(center, 15, Paint()..color = g == Finish.lemon ? AppColors.drinkLemon : AppColors.drinkCitrus);
      canvas.drawCircle(
        center,
        15,
        Paint()
          ..color = AppColors.ivory
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final seg = Paint()
        ..color = AppColors.ivory.withValues(alpha: 0.7)
        ..strokeWidth = 1.2;
      canvas.drawLine(const Offset(96, 13), const Offset(96, 39), seg);
      canvas.drawLine(const Offset(83, 26), const Offset(109, 26), seg);
      canvas.drawLine(const Offset(87, 17), const Offset(105, 35), seg);
      canvas.drawLine(const Offset(105, 17), const Offset(87, 35), seg);
    } else if (g == Finish.honey) {
      final drop = Path()
        ..moveTo(30, 28)
        ..quadraticBezierTo(30, 44, 34, 48)
        ..quadraticBezierTo(38, 44, 38, 28)
        ..close();
      canvas.drawPath(drop, Paint()..color = AppColors.amber);
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.look.liquid != look.liquid ||
      old.look.bottom != look.bottom ||
      old.look.garnish != look.garnish ||
      old.look.level != look.level;
}
