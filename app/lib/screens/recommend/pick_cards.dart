import 'package:flutter/material.dart';

import '../../models/sool.dart';
import '../../widgets/sool_card.dart';
import '../../widgets/sool_gallery.dart';

/// 추천 결과 카드(이유 글과 함께). 넓은 화면은 2~3열, 휴대폰은 한 줄에 한 장.
class PickCards extends StatelessWidget {
  const PickCards({super.key, required this.picks});
  final List<({Sool sool, String note})> picks;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 24.0;
        final columns = c.maxWidth >= 1000 ? 3 : (c.maxWidth >= SoolGallery.wideFrom ? 2 : 1);
        final width = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final p in picks)
              SizedBox(
                width: width,
                child: SoolCard(sool: p.sool, note: p.note),
              ),
          ],
        );
      },
    );
  }
}
