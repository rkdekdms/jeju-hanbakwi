import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'night_chip.dart';
import 'sool_card.dart';

/// 술 목록. 좁은 화면(휴대폰)은 3열 진열장 9개씩, 넓은 화면은 큰 카드 2~3열 6개씩(웹 SoolShelf · SoolGrid).
/// 갈래 · 양조장이 바뀌면 부르는 쪽이 [key] 를 바꿔 처음 개수부터 다시 보여 줍니다.
class SoolGallery extends StatefulWidget {
  const SoolGallery({super.key, required this.sools, required this.all});
  final List<Sool> sools;

  /// 지도 탭의 술 전부. 카드의 "이 양조장의 다른 술"을 찾는 데 씁니다.
  final List<Sool> all;

  /// 이 너비 이상이면 큰 카드(웹의 sm = 640px)
  static const wideFrom = 640.0;

  @override
  State<SoolGallery> createState() => _SoolGalleryState();
}

class _SoolGalleryState extends State<SoolGallery> {
  int? _count; // null = 아직 화면 너비를 모름(처음 개수는 너비로 정함)

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= SoolGallery.wideFrom;
        final step = wide ? gridStep : shelfStep;
        final total = widget.sools.length;
        final count = (_count ?? step).clamp(0, total);
        final visible = widget.sools.take(count).toList();
        return Column(
          children: [
            if (wide) _grid(visible, c.maxWidth) else _shelf(visible, c.maxWidth),
            if (count < total) ...[
              const SizedBox(height: 24),
              NightChip(
                label: context.strings.shelfMore(count, total),
                selected: false,
                onTap: () => setState(() => _count = nextShelfCount(count, total, step: step)),
              ),
            ],
          ],
        );
      },
    );
  }

  /// 큰 카드 2~3열. 카드 높이가 제각각이라 GridView 대신 Wrap 으로 줄을 채웁니다.
  Widget _grid(List<Sool> visible, double width) {
    const gap = 24.0;
    final columns = width >= 1000 ? 3 : 2;
    final cardWidth = (width - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final s in visible)
          SizedBox(
            width: cardWidth,
            child: SoolCard(
              sool: s,
              others: sameBreweryOthers(widget.all, s),
              onOpenOther: (other) => showSoolSheet(context, other, all: widget.all),
            ),
          ),
      ],
    );
  }

  /// 휴대폰 진열장: 3열 작은 카드(사진 + 이름). 누르면 아래에서 올라오는 창에 자세한 카드.
  Widget _shelf(List<Sool> visible, double width) {
    const gap = 8.0;
    final cardWidth = (width - gap * 2) / 3;
    return Wrap(
      spacing: gap,
      runSpacing: 20,
      children: [
        for (final s in visible)
          SizedBox(
            width: cardWidth,
            child: _MiniCard(
              sool: s,
              onOpen: () => showSoolSheet(context, s, all: widget.all),
            ),
          ),
      ],
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({required this.sool, required this.onOpen});
  final Sool sool;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    // 화면 읽기 프로그램이 "누를 수 있는 술 이름"으로 읽도록 버튼으로 알립니다.
    return Semantics(
      button: true,
      label: sool.name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppRadius.soft),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.soft),
              child: SizedBox(
                height: 140,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SoolPhoto(sool: sool, showCredit: false, compact: true),
                    Positioned(top: 6, right: 6, child: FavoriteMark(soolId: sool.id)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              sool.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

/// 아래에서 올라오는 창에 술 카드 한 장. 바깥을 누르거나 아래로 끌거나 "닫기"로 닫힙니다.
/// [all] 을 주면 카드에 "이 양조장의 다른 술"이 나오고, 누르면 이 창을 닫고 그 술의 창을 엽니다.
Future<void> showSoolSheet(BuildContext context, Sool sool, {List<Sool> all = const []}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (sheet) => FractionallySizedBox(
      heightFactor: 0.88,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: NightChip(label: sheet.strings.sheetClose, selected: false, onTap: () => Navigator.of(sheet).pop()),
          ),
          const SizedBox(height: 12),
          SoolCard(
            sool: sool,
            others: sameBreweryOthers(all, sool),
            onOpenOther: (other) {
              Navigator.of(sheet).pop();
              // 창을 연 화면(context)으로 새 창을 엽니다. 닫힌 창의 context 는 더 쓸 수 없어서입니다.
              showSoolSheet(context, other, all: all);
            },
          ),
        ],
      ),
    ),
  );
}
