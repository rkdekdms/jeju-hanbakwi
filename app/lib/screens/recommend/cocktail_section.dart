import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../cocktails.dart';
import '../../theme.dart';
import '../../widgets/night_chip.dart';
import '../../widgets/web_photo.dart';
import 'cocktail_notes_section.dart';

/// 추천 탭 맨 아래: 제주 술로 만드는 홈 칵테일 카드(웹 CocktailRecipes 와 같은 내용).
/// 데이터는 앱 안 임시 데이터(cocktails.dart)라 서버를 부르지 않습니다.
/// 휴대폰에서는 카드가 한 줄에 하나라 6장이 너무 길어, 처음엔 [firstCount]장만 보이고 "더 보기"로 나머지를 엽니다.
class CocktailSection extends StatefulWidget {
  const CocktailSection({super.key});

  static const firstCount = 3;

  @override
  State<CocktailSection> createState() => _CocktailSectionState();
}

class _CocktailSectionState extends State<CocktailSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final all = cocktailsOf(s.lang);
    final items = _showAll
        ? all
        : all.take(CocktailSection.firstCount).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 방법 타일이 이름을 보여 주므로 큰 제목 없이 한 줄 설명만 보여 줍니다.
        Text(s.cocktailLead, style: AppText.lead),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, c) {
            const gap = 16.0;
            final columns = c.maxWidth >= 1000
                ? 3
                : (c.maxWidth >= 640 ? 2 : 1);
            final width = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final item in items)
                  SizedBox(width: width, child: _CocktailCard(item)),
              ],
            );
          },
        ),
        if (items.length < all.length) ...[
          const SizedBox(height: 16),
          Center(
            child: NightChip(
              label: s.shelfMore(items.length, all.length),
              selected: false,
              onTap: () => setState(() => _showAll = true),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(s.cocktailNote, style: AppText.small),
        const SizedBox(height: 32),
        const CocktailNotesSection(),
      ],
    );
  }
}

class _CocktailCard extends StatelessWidget {
  const _CocktailCard(this.cocktail);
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 16,
                ),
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
                  Text(
                    c.style,
                    style: const TextStyle(fontSize: 12, color: AppColors.ash),
                  ),
                  const SizedBox(height: 2),
                  Text(c.name, style: AppText.section.copyWith(fontSize: 22)),
                  const SizedBox(height: 2),
                  Text(
                    '${s.cocktailBase} · ${c.soolName}',
                    style: const TextStyle(fontSize: 13, color: AppColors.ash),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    c.ingredients.join(' · '),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.amber,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    c.method,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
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
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.ivoryMuted,
                    ),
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
