import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../cocktails.dart';
import '../../theme.dart';
import '../../widgets/state_views.dart';
import '../../widgets/web_photo.dart';
import 'cocktail_mixer.dart';

/// 추천 탭 맨 아래: 제주 술로 만드는 홈 칵테일 카드(웹 CocktailRecipes 와 같은 내용).
/// 데이터는 앱 안 임시 데이터(cocktails.dart)라 서버를 부르지 않습니다.
class CocktailSection extends StatelessWidget {
  const CocktailSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final items = cocktailsOf(s.lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHead(title: s.cocktailTitle, lead: s.cocktailLead),
        const SizedBox(height: 24),
        const CocktailMixer(),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, c) {
            const gap = 16.0;
            final columns = c.maxWidth >= 1000 ? 3 : (c.maxWidth >= 640 ? 2 : 1);
            final width = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final item in items) SizedBox(width: width, child: CocktailCard(item))],
            );
          },
        ),
        const SizedBox(height: 16),
        Text(s.cocktailNote, style: AppText.small),
      ],
    );
  }
}

/// 칵테일 카드 한 장. 조합 놀이(CocktailMixer)의 결과 카드로도 씁니다.
class CocktailCard extends StatelessWidget {
  const CocktailCard(this.cocktail, {super.key});
  final Cocktail cocktail;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = cocktail;
    return Card(
      clipBehavior: Clip.antiAlias,
      // 사진은 높이를 정해 둡니다(IntrinsicHeight 는 사진 위젯 높이를 잴 수 없어 쓰지 않음).
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 바탕 술 사진(웹에서 받음): 다듬은 누끼 → 없으면 목록 상품 사진 → 그것도 없으면 빈 칸.
          SizedBox(
            width: 120,
            height: 180,
            child: ColoredBox(
              color: AppColors.nightRaised,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
                child: WebPhoto(
                  path: cocktailPhoto(c),
                  fit: BoxFit.contain,
                  semanticLabel: c.soolName,
                  fallback: WebPhoto(
                    path: cocktailFallbackPhoto(c),
                    fit: BoxFit.contain,
                    semanticLabel: c.soolName,
                    fallback: const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.style, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
                  const SizedBox(height: 2),
                  Text(c.name, style: AppText.section.copyWith(fontSize: 22)),
                  const SizedBox(height: 2),
                  Text('${s.cocktailBase} · ${c.soolName}', style: const TextStyle(fontSize: 13, color: AppColors.ash)),
                  const SizedBox(height: 10),
                  Text(
                    c.ingredients.join(' · '),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.amber),
                  ),
                  const SizedBox(height: 8),
                  Text(c.method, style: const TextStyle(fontSize: 14, height: 1.5)),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${s.cocktailTip} · ',
                          style: const TextStyle(color: AppColors.ash),
                        ),
                        TextSpan(text: c.tip),
                      ],
                    ),
                    style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.ivoryMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
