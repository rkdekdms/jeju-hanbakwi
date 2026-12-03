import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../cocktails.dart';
import '../theme.dart';
import 'links.dart';
import 'state_views.dart';

/// 경험하기 탭 아래: 제주 술 칵테일 레시피 카드(cocktails.dart). 웹 CocktailRecipes.tsx 와 같은 차례로
/// 재료(분량) · 만드는 순서 · 원문 링크를 보여 줍니다.
class CocktailRecipes extends StatelessWidget {
  const CocktailRecipes({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final items = cocktailsOf(s.lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHead(title: s.cocktailTitle, lead: s.cocktailLead),
        const SizedBox(height: 8),
        Text(s.cocktailChecked(items.length, cocktailsChecked), style: AppText.small),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, c) {
            const gap = 24.0;
            final columns = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 600 ? 2 : 1);
            final width = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final r in items) SizedBox(width: width, child: _CocktailCard(r))],
            );
          },
        ),
        const SizedBox(height: 24),
        Text(s.cocktailNotice, style: AppText.small),
      ],
    );
  }
}

class _CocktailCard extends StatelessWidget {
  const _CocktailCard(this.recipe);
  final Cocktail recipe;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ash);
    const body = TextStyle(fontSize: 14, height: 1.5);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(recipe.base, style: AppText.eyebrow),
            const SizedBox(height: 6),
            Text(recipe.name, style: AppText.section),
            const SizedBox(height: 12),
            Text('${s.cocktailBy}  ${recipe.by}', style: body),
            if (recipe.glass.isNotEmpty) Text('${s.cocktailGlass}  ${recipe.glass}', style: body),
            const SizedBox(height: 16),
            Text(s.cocktailIngredients, style: label),
            const SizedBox(height: 6),
            for (final (name, amount) in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(name, style: body)),
                    Text(amount, style: body.copyWith(color: AppColors.ivoryMuted)),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(s.cocktailSteps, style: label),
            const SizedBox(height: 6),
            for (final (i, step) in recipe.steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('${i + 1}. $step', style: body.copyWith(color: AppColors.ivoryMuted)),
              ),
            if (recipe.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(recipe.note, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
            ],
            const SizedBox(height: 8),
            const Divider(height: 1),
            LinkText(s.cocktailSource(recipe.source.outlet, recipe.source.date), url: recipe.source.url),
          ],
        ),
      ),
    );
  }
}
