import 'package:flutter/material.dart';

import '../theme.dart';

/// 웹의 nightChip: 알약 모양, 고르면 감귤빛으로 채워집니다. [hint] 는 옆에 붙는 작은 설명.
class NightChip extends StatelessWidget {
  const NightChip({super.key, required this.label, required this.selected, required this.onTap, this.hint = ''});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      side: BorderSide(color: selected ? AppColors.amber : AppColors.nightLine),
      label: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: label),
            if (hint.isNotEmpty)
              TextSpan(
                text: '  $hint',
                style: TextStyle(
                  fontSize: 12,
                  color: selected ? AppColors.night.withValues(alpha: 0.7) : AppColors.ash,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
