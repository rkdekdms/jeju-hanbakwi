import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';

/// 술 카드의 "내 별점"(누르는 별 다섯 개). 각자 기록용이라 이 기기에만 저장하고, 다른 사람의 별점이나 평균은 없습니다.
class MyRating extends StatelessWidget {
  const MyRating({super.key, required this.soolId, required this.soolName});
  final String soolId;
  final String soolName;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final ratings = AppScope.of(context).ratings;
    return ListenableBuilder(
      listenable: ratings,
      builder: (context, _) {
        final stars = ratings.of(soolId);
        return Semantics(
          label: s.ratingLabel(soolName),
          container: true,
          // 좁은 카드(영어 문구가 길 때)에서도 넘치지 않게 줄을 바꿀 수 있게 둡니다.
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(s.ratingMine, style: const TextStyle(fontSize: 13, color: AppColors.ash)),
              const SizedBox(width: 4),
              for (var n = 1; n <= 5; n++)
                IconButton(
                  tooltip: s.ratingStar(n),
                  isSelected: stars >= n,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.star, color: AppColors.nightLine),
                  selectedIcon: const Icon(Icons.star, color: AppColors.amber),
                  // 같은 별을 다시 누르면 별점을 지웁니다.
                  onPressed: () => ratings.setRating(soolId, n),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// 진열장 작은 카드에 붙는 표시(누를 수는 없음): 별점을 매긴 술이면 작은 "★4".
class RatingMark extends StatelessWidget {
  const RatingMark({super.key, required this.soolId});
  final String soolId;

  @override
  Widget build(BuildContext context) {
    final ratings = AppScope.of(context).ratings;
    return ListenableBuilder(
      listenable: ratings,
      builder: (context, _) {
        final stars = ratings.of(soolId);
        if (stars == 0) return const SizedBox.shrink();
        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.night.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            child: Text(
              '★$stars',
              semanticsLabel: context.strings.ratingMark(stars),
              style: const TextStyle(fontSize: 12, color: AppColors.amber),
            ),
          ),
        );
      },
    );
  }
}
