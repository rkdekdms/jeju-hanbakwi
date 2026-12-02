import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'brand.dart';
import 'controllers/favorites_controller.dart';
import 'screens/age_gate.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

/// 앱의 뿌리: (나이 확인) → 탭 틀. api · 즐겨찾기 저장소를 밖에서 받으므로 테스트에서 가짜를 넣을 수 있습니다.
class TamraApp extends StatefulWidget {
  const TamraApp({super.key, required this.api, this.favoriteStorage});
  final ApiClient api;

  /// 즐겨찾기를 둘 곳. 주지 않으면 메모리에만 둡니다(테스트). 앱은 main.dart 에서 기기 저장소를 넘깁니다.
  final FavoriteStorage? favoriteStorage;

  @override
  State<TamraApp> createState() => _TamraAppState();
}

class _TamraAppState extends State<TamraApp> {
  late final FavoritesController _favorites = FavoritesController(widget.favoriteStorage ?? MemoryFavoriteStorage())
    ..load();

  @override
  void dispose() {
    _favorites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      favorites: _favorites,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // 나이 확인을 맨 바깥에 두어서, 어느 탭보다 먼저 묻습니다.
        home: const AgeGate(child: HomeShell()),
      ),
    );
  }
}
