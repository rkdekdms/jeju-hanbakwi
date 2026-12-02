import 'package:flutter/material.dart';

import '../app_lang.dart';
import '../app_scope.dart';
import '../brand.dart';
import '../theme.dart';

/// 화면 언어 바꾸기: 지구본 + 지금 언어 이름 + ▾ 가 든 테두리 알약 버튼 하나.
/// 누르면 작은 메뉴(한국어 · English)가 열리고, 지금 언어에 체크가 붙습니다(웹과 같은 모양).
/// 나이 확인 화면과 맨 위 이름 줄 오른쪽에 둬서, 외국인 방문객이 들어오기 전에도 바꿀 수 있게 합니다.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  /// 화면이 이보다 좁으면 이름 줄이 넘치지 않게 지구본만 보여 줍니다.
  static const compactBelow = 360.0;

  @override
  Widget build(BuildContext context) {
    // AppScope 는 언어가 바뀔 때마다 새로 만들어지므로, 여기서 꺼내 쓰면 버튼 글도 함께 바뀝니다.
    final language = AppScope.of(context).language;
    final current = language.lang;
    final compact = MediaQuery.sizeOf(context).width < compactBelow;
    // 화면 읽기 프로그램에는 툴팁 "언어 / Language" 와 지금 언어 이름이 함께 읽힙니다(지구본만 보일 때도 툴팁으로 알 수 있음).
    return PopupMenuButton<AppLang>(
      tooltip: Strings.langLabel,
      initialValue: current,
      onSelected: language.choose,
      position: PopupMenuPosition.under,
      itemBuilder: (context) => [
        for (final lang in AppLang.values)
          CheckedPopupMenuItem(value: lang, checked: lang == current, child: Text(Strings.langName(lang))),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.nightLine),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 18, color: AppColors.ivory),
            if (!compact) ...[
              const SizedBox(width: 6),
              Text(Strings.langName(current), style: const TextStyle(fontSize: 13, color: AppColors.ivory)),
              const SizedBox(width: 2),
              const Icon(Icons.expand_more, size: 18, color: AppColors.ivoryMuted),
            ],
          ],
        ),
      ),
    );
  }
}
