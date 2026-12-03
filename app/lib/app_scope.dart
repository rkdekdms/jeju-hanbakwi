import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'brand.dart';
import 'controllers/ai_key_controller.dart';
import 'controllers/cocktail_notes_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/language_controller.dart';
import 'controllers/ratings_controller.dart';

/// 화면 어디서든 api · 즐겨찾기 · 언어를 꺼내 쓰게 해 주는 통로.
/// (provider 같은 패키지 없이 Flutter 기본 InheritedWidget 만 씁니다.)
class AppScope extends InheritedWidget {
  AppScope({
    super.key,
    required this.api,
    required this.favorites,
    required this.language,
    required this.aiKey,
    required this.notes,
    required this.ratings,
    required super.child,
  }) : strings = language.strings;

  final ApiClient api;

  /// 즐겨찾기한 술. 바뀌면 이것을 듣는 화면(ListenableBuilder)만 다시 그립니다.
  final FavoritesController favorites;

  /// 화면 언어. 언어 버튼이 여기에 고른 값을 알립니다.
  final LanguageController language;

  /// AI 추천에 붙일 기기 번호 · 내 Gemini API 키(이 기기에만 저장).
  final AiKeyController aiKey;

  /// 내 칵테일 노트(이 기기에만 저장). 탭을 오가도 남도록 앱 뿌리에서 한 번 만듭니다.
  final CocktailNotesController notes;

  /// 내 별점(각자 기록용, 이 기기에만 저장).
  final RatingsController ratings;

  /// 이 AppScope 를 만들 때의 언어 문구. app.dart 가 언어가 바뀔 때마다 새로 만듭니다.
  final Strings strings;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 가 위젯 트리에 없어요.');
    return scope!;
  }

  // api · 즐겨찾기는 바뀌지 않고, 언어만 바뀝니다. 언어가 바뀌면 문구를 쓰는 모든 화면을 다시 그립니다.
  @override
  bool updateShouldNotify(AppScope oldWidget) => strings != oldWidget.strings;
}

extension ScopeStrings on BuildContext {
  /// 지금 언어의 화면 문구. AppScope 없이 위젯 하나만 띄우는 테스트에서는 한국어를 씁니다.
  Strings get strings => dependOnInheritedWidgetOfExactType<AppScope>()?.strings ?? Strings.ko;
}
