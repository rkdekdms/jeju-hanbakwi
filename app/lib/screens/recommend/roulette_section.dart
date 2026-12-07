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

  /// 슬롯 한 줄(높이 64). 가운데 줄은 크게, 위아래는 흐리게.
  Widget _row(String text, {bool center = false, bool done = false}) =>
      SizedBox(
        height: 64,
        child: Center(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: center
                ? AppText.heroTitle.copyWith(
                    fontSize: 24,
                    color: done ? AppColors.amber : AppColors.ivory,
                  )
                : TextStyle(
                    fontSize: 17,
                    color: AppColors.ash.withValues(alpha: 0.5),
                  ),
          ),
        ),
      );

  Widget _deck(RouletteController c, Strings s) {
    final done = c.result != null;
    final n = c.items.length;
    final cur = c.shown;
    // 슬롯 창에 보이는 세 줄: 앞 · 지금 · 다음. 이웃은 목록에서 이웃한 술로 채웁니다.
    final i = cur == null ? -1 : c.items.indexOf(cur);
    final prev = i < 0 ? '' : c.items[(i + n - 1) % n].name;
    final next = i < 0 ? '' : c.items[(i + 1) % n].name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 슬롯 창: 가운데 줄이 "뽑힌 줄". 이름이 한 칸씩 위로 밀려 올라옵니다.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Container(
              height: 194, // 세 줄(64×3) + 위아래 테두리 2
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.nightCard,
                border: Border.all(color: AppColors.nightLine),
                borderRadius: BorderRadius.circular(AppRadius.soft),
              ),
              child: Stack(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 110),
                    layoutBuilder: (current, previous) =>
                        Stack(children: [...previous, ?current]),
                    transitionBuilder: (child, anim) => SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.34),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                    child: Column(
                      key: ValueKey('${c.shown?.id}-${c.spinning}'),
                      children: [
                        _row(prev),
                        _row(cur?.name ?? '?', center: true, done: done),
                        _row(next),
                      ],
                    ),
                  ),
                  // 가운데 줄 표시
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 64,
                    height: 64,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: done
                              ? AppColors.amber.withValues(alpha: 0.1)
                              : null,
                          border: Border.symmetric(
                            horizontal: BorderSide(
                              color: done
                                  ? AppColors.amber
                                  : AppColors.amber.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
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
}
