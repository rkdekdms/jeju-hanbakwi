import 'package:flutter/material.dart';

import '../theme.dart';

/// 추천 방법 하나: 아이콘 · 이름 · 한 줄 설명. [key] 는 고른 방법을 가리키는 값(food · taste …).
class MethodTile {
  const MethodTile({
    required this.key,
    required this.icon,
    required this.label,
    required this.hint,
  });
  final String key;
  final IconData icon;
  final String label;
  final String hint;
}

/// 추천 화면 위의 방법 고르기: 2열 타일. 폰 너비에서 칩이 한 줄에 안 들어가 하나만 밑으로 떨어지던 것을
/// 막고(2개씩 나란히), 아이콘과 한 줄 설명을 달아 칩 대신 씁니다.
class MethodTiles extends StatelessWidget {
  const MethodTiles({
    super.key,
    required this.tiles,
    required this.selected,
    required this.onSelect,
  });
  final List<MethodTile> tiles;
  final String selected;
  final ValueChanged<String> onSelect;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    // 두 개씩 한 줄. 타일 수가 홀수여도 마지막 줄은 빈 자리로 채워 너비를 맞춥니다.
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      final pair = tiles.skip(i).take(2).toList();
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : _gap),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < 2; j++) ...[
                  if (j == 1) const SizedBox(width: _gap),
                  Expanded(
                    child: j < pair.length
                        ? _Tile(
                            tile: pair[j],
                            selected: selected == pair[j].key,
                            onTap: () => onSelect(pair[j].key),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.tile,
    required this.selected,
    required this.onTap,
  });
  final MethodTile tile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.soft);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? AppColors.amber.withValues(alpha: 0.14)
            : AppColors.night,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? AppColors.amber : AppColors.nightLine,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  tile.icon,
                  size: 26,
                  color: selected ? AppColors.amber : AppColors.ash,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tile.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: selected ? AppColors.amber : AppColors.ivory,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tile.hint,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.ash,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
