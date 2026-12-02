import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import 'brand_logo.dart';
import 'state_views.dart';

/// 각 탭 스크롤 맨 끝의 바닥글: 로고 · 회사 소개 · 자료 출처 · 학습용 안내 · 음주 경고.
/// 어느 탭에서든 끝까지 내리면 같은 안내를 보게 하려고 한 위젯으로 모았습니다(웹의 바닥글과 같은 내용).
/// 탭 목록의 좌우 여백 밖까지 띠가 닿도록, 화면 쪽에서 여백 없이 목록 맨 끝에 붙입니다.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.nightRaised,
        border: Border(top: BorderSide(color: AppColors.nightLine)),
      ),
      padding: const EdgeInsets.all(24),
      child: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BrandLogo(height: 36),
            const SizedBox(height: 16),
            Text(
              s.footerCompany,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ivory),
            ),
            const SizedBox(height: 8),
            Text(s.footerAbout, style: AppText.small),
            Text(s.footerHistory, style: AppText.small),
            Text(s.footerPlace, style: AppText.small),
            const SizedBox(height: 12),
            Text(s.footerData, style: AppText.small),
            Text(s.learningNotice, style: AppText.small),
            Text(s.footerCopyright, style: AppText.small),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            // 술을 다루는 화면이라 법정 음주 경고 문구를 모든 탭 끝에 둡니다.
            Text(s.drinkWarning, style: const TextStyle(fontSize: 12, color: AppColors.ash, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
