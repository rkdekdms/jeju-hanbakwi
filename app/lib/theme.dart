import 'package:flutter/material.dart';

/// 디자인 토큰(docs/design.md 의 "탐라아라길 화면 전용 토큰"). 웹 globals.css 의 night · ivory · amber 와 같은 값입니다.
/// 색 · 모서리 값은 이 파일에서만 정의합니다.
class AppColors {
  static const night = Color(0xFF14120F); // 페이지 바탕
  static const nightCard = Color(0xFF1C1915); // 카드 바탕
  static const nightRaised = Color(0xFF24201B); // 그림·사진 자리, 학습용 표시 줄
  static const nightLine = Color(0xFF3A342C); // 구분선, 칩 테두리
  static const ivory = Color(0xFFEFE9DD); // 본문 글자
  static const ivoryMuted = Color(0xFFC9C1B2); // 설명 글자
  static const ash = Color(0xFFA39C8E); // 보조 글자
  static const amber = Color(0xFFD98A4E); // 강조(감귤빛), 선택된 칩, 주요 버튼

  // 지도 서비스들의 자체 브랜드 색. 핀 창 길찾기 버튼의 작은 표시(N · K)에만 씁니다.
  // 사람들이 이미 아는 색이라 글을 읽기 전에 어느 지도 앱인지 알아보게 합니다.
  static const naver = Color(0xFF03C75A); // 네이버 초록
  static const kakao = Color(0xFFFEE500); // 카카오 노랑
  static const kakaoInk = Color(0xFF191919); // 카카오 노랑 위 글자

  // 홈 칵테일 조합 놀이의 잔 색(cocktail_mix.dart 의 DrinkColor). 웹 globals.css --color-drink-* 와 같은 값
  static const drinkClear = Color(0xFFCFE4E0); // 투명한 술 · 탄산
  static const drinkCitrus = Color(0xFFF2A541); // 감귤빛 술 · 주스
  static const drinkMilk = Color(0xFFF3ECE0); // 우유 · 막걸리
  static const drinkCoffee = Color(0xFF6B4226); // 커피술
  static const drinkSunset = Color(0xFFC4453B); // 가라앉은 석류 시럽
  static const drinkLemon = Color(0xFFEAD66B); // 레몬 조각
}

class AppRadius {
  static const double soft = 4; // 카드 · 사진 (버튼은 알약 모양, buildTheme 참고)
  static const double pill = 999; // 칩 · 검색창
}

/// 제목 글자. 웹은 명조(Noto Serif KR)를 쓰지만, 앱은 글꼴 파일을 늘리지 않으려고
/// 함께 넣은 Pretendard 를 굵기만 달리해 씁니다.
class AppText {
  static const title = TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.ivory, height: 1.3);
  static const section = TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ivory, height: 1.3);
  // 한글은 자간을 벌리면 낱자로 흩어져 읽기 어려워(웹도 같음) 자간 없이 조금 굵게 씁니다.
  static const eyebrow = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.amber);
  static const lead = TextStyle(fontSize: 15, color: AppColors.ivoryMuted, height: 1.5);
  static const small = TextStyle(fontSize: 13, color: AppColors.ash, height: 1.5);
  // 지도 탭 맨 위 머리글. 다른 탭보다 한 단계 크게, 설명은 줄 간격을 넉넉히 해 두 줄이어도 읽기 쉽게 합니다.
  static const heroTitle = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.ivory, height: 1.25);
  static const heroLead = TextStyle(fontSize: 16, color: AppColors.ivoryMuted, height: 1.6);
  // 숫자 요약 칸: 숫자만 크게 감귤색으로, 나머지 낱말은 본문 크기로 둬 숫자가 먼저 눈에 들어오게 합니다.
  static const statNumber = TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.amber, height: 1.2);
  static const statWord = TextStyle(fontSize: 14, color: AppColors.ivory, height: 1.2);
}

ThemeData buildTheme() {
  final scheme = const ColorScheme.dark().copyWith(
    primary: AppColors.amber,
    onPrimary: AppColors.night,
    secondary: AppColors.amber,
    surface: AppColors.night,
    onSurface: AppColors.ivory,
    outline: AppColors.nightLine,
  );
  // 버튼은 채운 것 · 테두리만 있는 것 모두 알약(타원) 모양 하나로 맞춥니다.
  // 둘이 다르면 나이 확인 화면처럼 나란히 있을 때 타원 · 네모로 어긋나 보였습니다(웹도 같음).
  const pill = StadiumBorder();
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.night,
    // 글꼴은 앱에 함께 넣은 Pretendard 를 씁니다. (pubspec.yaml 의 fonts)
    // textTheme 은 따로 주지 않습니다. Typography.xxx 를 넣으면 그 안의 Roboto 가 한글 너비를 틀어지게 합니다.
    fontFamily: 'Pretendard',
    dividerColor: AppColors.nightLine,
    // Material 3 의 Divider 는 dividerColor 대신 이 값을 봅니다(없으면 밝은 선이 그어짐).
    dividerTheme: const DividerThemeData(color: AppColors.nightLine),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.night,
      foregroundColor: AppColors.ivory,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.nightCard,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.soft)),
        side: BorderSide(color: AppColors.nightLine),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.amber.withValues(alpha: 0.4) : AppColors.amber,
        ),
        foregroundColor: const WidgetStatePropertyAll(AppColors.night),
        textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: 'Pretendard', fontWeight: FontWeight.w700)),
        minimumSize: const WidgetStatePropertyAll(Size(64, 52)), // 테두리 버튼과 같은 높이
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.nightLine)),
        foregroundColor: const WidgetStatePropertyAll(AppColors.ivory),
        minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
      ),
    ),
    textButtonTheme: const TextButtonThemeData(
      style: ButtonStyle(foregroundColor: WidgetStatePropertyAll(AppColors.amber)),
    ),
    chipTheme: const ChipThemeData(
      shape: StadiumBorder(side: BorderSide(color: AppColors.nightLine)),
      backgroundColor: AppColors.night,
      selectedColor: AppColors.amber,
      // 칩 글자 스타일에는 글꼴과 크기를 꼭 함께 적습니다(웹 실행에서 한글이 잘려 보이는 것을 막음).
      labelStyle: TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: AppColors.ivory),
      secondaryLabelStyle: TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: AppColors.night),
      showCheckmark: false,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.nightCard,
      hintStyle: TextStyle(color: AppColors.ash),
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
        borderSide: BorderSide(color: AppColors.nightLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
        borderSide: BorderSide(color: AppColors.nightLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
        borderSide: BorderSide(color: AppColors.amber, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.nightCard,
      indicatorColor: AppColors.amber.withValues(alpha: 0.25),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: AppColors.nightCard,
      indicatorColor: AppColors.amber.withValues(alpha: 0.25),
    ),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: AppColors.night),
    // 언어 메뉴처럼 작게 열리는 메뉴: 카드와 같은 바탕 · 테두리로 어두운 화면에 맞춥니다.
    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.nightCard,
      textStyle: TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: AppColors.ivory),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.soft)),
        side: BorderSide(color: AppColors.nightLine),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.amber),
  );
}
