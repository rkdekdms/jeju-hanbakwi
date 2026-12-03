import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/api_client.dart';
import 'app.dart';
import 'controllers/ai_key_controller.dart';
import 'controllers/cocktail_notes_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/language_controller.dart';
import 'controllers/ratings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 한글 글꼴을 먼저 다 불러온 뒤 화면을 그립니다.
  // 글꼴이 늦게 오면 첫 화면의 칩·버튼 너비가 잘못 계산되어 글자가 잘립니다(웹 실행에서 발생).
  await _loadFonts();

  // 서버 주소는 env.json 의 API_URL (config.dart). 로그인은 쓰지 않습니다.
  // 즐겨찾기 · 고른 언어는 로그인이 없어서 서버가 아니라 이 기기에 둡니다.
  runApp(
    TamraApp(
      api: ApiClient(),
      favoriteStorage: DeviceFavoriteStorage(),
      languageStorage: DeviceLanguageStorage(),
      aiKeyStorage: DeviceAiKeyStorage(),
      noteStorage: DeviceNoteStorage(),
      ratingStorage: DeviceRatingStorage(),
    ),
  );
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Pretendard')
    ..addFont(rootBundle.load('assets/fonts/Pretendard-Regular.otf'))
    ..addFont(rootBundle.load('assets/fonts/Pretendard-Bold.otf'));
  await loader.load();
}
