import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../theme.dart';

/// 술 카드의 하트 버튼. 누르면 즐겨찾기에 넣고 빼며, 사진 위에 얹을 수 있게 둥근 바탕을 깝니다.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.soolId, required this.soolName});
  final String soolId;
  final String soolName;

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favorites;
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final on = favorites.contains(soolId);
        return Material(
          color: AppColors.night.withValues(alpha: 0.7),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: on ? Brand.favoriteRemove(soolName) : Brand.favoriteAdd(soolName),
            isSelected: on,
            icon: const Icon(Icons.favorite_border, color: AppColors.ivory),
            selectedIcon: const Icon(Icons.favorite, color: AppColors.amber),
            onPressed: () => favorites.toggle(soolId),
          ),
        );
      },
    );
  }
}

/// 진열장 작은 카드에 붙는 표시(누를 수는 없음): 즐겨찾기한 술이면 작은 하트.
class FavoriteMark extends StatelessWidget {
  const FavoriteMark({super.key, required this.soolId});
  final String soolId;

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favorites;
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) => favorites.contains(soolId)
          ? const Icon(Icons.favorite, size: 18, color: AppColors.amber, semanticLabel: Brand.favoriteMark)
          : const SizedBox.shrink(),
    );
  }
}
