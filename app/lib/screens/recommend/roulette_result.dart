import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../models/sool.dart';
import '../../sool_utils.dart';
import '../../theme.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/sool_card.dart';

/// 룰렛이 뽑은 술을 보여 주는 "오늘의 한 병" 카드. 목록용 SoolCard 와 달리 한 병만 크게 돋보이게 합니다:
/// 병 사진(빛이 비치는 무대) · 갈래/도수/수상 알약 · 이름 · 양조장 · 소개 세 줄 · 자세히 보기.
/// 자세히 보기와 하트는 목록 카드와 같은 것(showSoolSheet · FavoriteButton)을 씁니다. 넓은 화면은 사진이 왼쪽.
class RouletteResult extends StatelessWidget {
  const RouletteResult({super.key, required this.sool, required this.all});
  final Sool sool;
  final List<Sool> all;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final spec = formatSpec(sool.abv, sool.volumeMl);
    final city = s.cityName(cityOf(sool.address));
    final summary = sool.intro.isNotEmpty
        ? sool.intro
        : (sool.feature.isNotEmpty ? sool.feature : s.soolNoIntro);
    final chips = [
      s.kindName(sool.kind),
      if (spec.isNotEmpty) spec,
      if (sool.awards.isNotEmpty) s.awardsCount(sool.awards.length),
    ];

    final photo = SizedBox(
      height: 220,
      child: SoolPhoto(sool: sool, showCredit: false),
    );
    final info = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 44), // 하트 자리
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in chips)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.nightLine),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      c,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.ivoryMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            sool.name,
            style: AppText.heroTitle.copyWith(
              fontSize: 26,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            city.isEmpty ? sool.brewery : '${sool.brewery} · $city',
            style: const TextStyle(fontSize: 13, color: AppColors.ivoryMuted),
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.ivoryMuted, height: 1.6),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () => showSoolSheet(context, sool, all: all),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.amber,
              side: const BorderSide(color: AppColors.amber),
              shape: const StadiumBorder(),
            ),
            child: Text(s.soolMore),
          ),
        ],
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.nightCard,
        border: Border.all(color: AppColors.amber),
        borderRadius: BorderRadius.circular(AppRadius.soft),
        boxShadow: [
          BoxShadow(
            color: AppColors.amber.withValues(alpha: 0.25),
            blurRadius: 40,
          ),
        ],
      ),
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 560
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: 240, child: photo),
                      Expanded(child: info),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [photo, info],
                  ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: const BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(AppRadius.soft),
                ),
              ),
              child: Text(
                s.rouletteBadge,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.night,
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: FavoriteButton(soolId: sool.id, soolName: sool.name),
          ),
        ],
      ),
    );
  }
}
