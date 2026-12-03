import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'controllers/ai_key_controller.dart';
import 'controllers/cocktail_notes_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/language_controller.dart';
import 'controllers/ratings_controller.dart';
import 'screens/age_gate.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

/// 앱의 뿌리: (나이 확인) → 탭 틀. api · 즐겨찾기 · 언어 저장소를 밖에서 받으므로 테스트에서 가짜를 넣을 수 있습니다.
class TamraApp extends StatefulWidget {
  const TamraApp({
    super.key,
    required this.api,
    this.favoriteStorage,
    this.languageStorage,
    this.aiKeyStorage,
    this.noteStorage,
    this.ratingStorage,
  });
  final ApiClient api;

  /// 즐겨찾기를 둘 곳. 주지 않으면 메모리에만 둡니다(테스트). 앱은 main.dart 에서 기기 저장소를 넘깁니다.
  final FavoriteStorage? favoriteStorage;

  /// 고른 언어를 둘 곳. 주지 않으면 메모리에만 둡니다(테스트).
  final LanguageStorage? languageStorage;

  /// 기기 번호 · 내 Gemini API 키를 둘 곳. 주지 않으면 메모리에만 둡니다(테스트).
  final AiKeyStorage? aiKeyStorage;

  /// 내 칵테일 노트를 둘 곳. 주지 않으면 메모리에만 둡니다(테스트).
  final NoteStorage? noteStorage;

  /// 내 별점을 둘 곳. 주지 않으면 메모리에만 둡니다(테스트).
  final RatingStorage? ratingStorage;

  @override
  State<TamraApp> createState() => _TamraAppState();
}

class _TamraAppState extends State<TamraApp> {
  late final FavoritesController _favorites = FavoritesController(widget.favoriteStorage ?? MemoryFavoriteStorage())
    ..load();
  late final CocktailNotesController _notes = CocktailNotesController(widget.noteStorage ?? MemoryNoteStorage())
    ..load();
  late final RatingsController _ratings = RatingsController(widget.ratingStorage ?? MemoryRatingStorage())..load();
  late final AiKeyController _aiKey = AiKeyController(widget.aiKeyStorage ?? MemoryAiKeyStorage())..load();
  late final LanguageController _language = LanguageController(widget.languageStorage ?? MemoryLanguageStorage())
    ..load();

  @override
  void dispose() {
    _favorites.dispose();
    _language.dispose();
    _aiKey.dispose();
    _notes.dispose();
    _ratings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 언어가 바뀌면 AppScope 를 새로 만들어 문구를 쓰는 화면만 다시 그립니다.
    // home 은 const 라 나이 확인 · 고른 탭 · 찾은 결과 같은 화면 상태는 그대로 남습니다.
    return ListenableBuilder(
      listenable: _language,
      builder: (context, _) => AppScope(
        api: widget.api,
        favorites: _favorites,
        language: _language,
        aiKey: _aiKey,
        notes: _notes,
        ratings: _ratings,
        child: MaterialApp(
          title: _language.strings.name,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          // 나이 확인을 맨 바깥에 두어서, 어느 탭보다 먼저 묻습니다.
          home: const AgeGate(child: HomeShell()),
        ),
      ),
    );
  }
}
