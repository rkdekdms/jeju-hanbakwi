import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import 'brand_logo.dart';

/// 맨 위 줄의 ⓘ 버튼. 누르면 아래에서 회사 소개 창([showAboutSheet])이 올라옵니다.
/// 웹은 모든 화면 맨 아래에 정보칸(SiteFooter.tsx)을 두지만, 앱은 탭마다 붙이면 화면이 무거워 보여서
/// 다른 앱들처럼 "필요할 때 열어 보는 정보"로 뺐습니다. 음주 경고는 나이 확인 화면에 있습니다.
class AboutButton extends StatelessWidget {
  const AboutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return IconButton(
      onPressed: () => showAboutSheet(context),
      tooltip: s.aboutOpen,
      icon: const Icon(Icons.info_outline, color: AppColors.ivoryMuted),
    );
  }
}

/// 회사 소개 창: 로고 → 회사 이름 → 소개 → 대표 · 주소 → 걸어온 길 → 자료 출처 · 음주 경고 · ©.
Future<void> showAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // 글이 길어도(큰 글씨 설정) 창 안에서 스크롤되게
    showDragHandle: true,
    backgroundColor: AppColors.nightRaised,
    builder: (context) => const _AboutBody(),
  );
}

class _AboutBody extends StatelessWidget {
  const _AboutBody();

  // 출처 · 경고 · ©: 회사 정보보다 한 단계 작은 글.
  static const _fine = TextStyle(fontSize: 12, color: AppColors.ash, height: 1.5);

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BrandLogo(height: 40),
            const SizedBox(height: 16),
            Text(
              s.footerCompany,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ivory),
            ),
            const SizedBox(height: 8),
            Text(s.footerAbout, style: AppText.small),
            Text(s.footerTrade, style: AppText.small),
            const SizedBox(height: 12),
            Text('${s.footerCeo} · ${s.footerPlace}', style: AppText.small),
            Text(s.footerHistory, style: AppText.small),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Text(s.aboutData, style: _fine),
            const SizedBox(height: 8),
            Text(s.drinkWarning, style: _fine),
            const SizedBox(height: 8),
            Text(s.footerCopyright, style: _fine),
          ],
        ),
      ),
    );
  }
}
