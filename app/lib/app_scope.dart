import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'controllers/favorites_controller.dart';

/// 화면 어디서든 api 와 즐겨찾기를 꺼내 쓰게 해 주는 통로.
/// (provider 같은 패키지 없이 Flutter 기본 InheritedWidget 만 씁니다.)
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.api, required this.favorites, required super.child});

  final ApiClient api;

  /// 즐겨찾기한 술. 바뀌면 이것을 듣는 화면(ListenableBuilder)만 다시 그립니다.
  final FavoritesController favorites;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 가 위젯 트리에 없어요.');
    return scope!;
  }

  // 안에 든 객체는 바뀌지 않으므로 다시 그릴 필요가 없습니다.
  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
