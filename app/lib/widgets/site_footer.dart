import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import 'brand_logo.dart';
import 'state_views.dart';

/// 각 탭 스크롤 맨 끝의 바닥글. 술 브랜드 사이트에서 흔한 차례:
/// 회사 정보(로고 · 소개 · 대표 · 주소) → 음주 경고 → 맨 끝 ©. (학습용 안내는 맨 위 띠에 있음)
/// 자료 출처는 지도 탭 아래에 따로 있어 여기에는 겹쳐 적지 않습니다.
/// 어느 탭에서든 끝까지 내리면 같은 안내를 보게 하려고 한 위젯으로 모았습니다(웹의 바닥글과 같은 내용).
/// 탭 목록의 좌우 여백 밖까지 띠가 닿도록, 화면 쪽에서 여백 없이 목록 맨 끝에 붙입니다.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  // 경고 · 맨 끝 줄: 회사 정보보다 한 단계 작은 글.
  static const _fine = TextStyle(fontSize: 12, color: AppColors.ash, height: 1.5);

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
            Text(s.footerTrade, style: AppText.small),
            const SizedBox(height: 12),
            Text('${s.footerCeo} · ${s.footerPlace}', style: AppText.small),
            Text(s.footerHistory, style: AppText.small),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            // 술을 다루는 화면이라 법정 음주 경고 문구를 모든 탭 끝에 둡니다.
            Text(s.drinkWarning, style: _fine),
            const SizedBox(height: 12),
            // 학습용 표시는 화면 맨 위 띠에 늘 있어 여기서는 겹쳐 적지 않습니다.
            Text(s.footerCopyright, style: _fine),
          ],
        ),
      ),
    );
  }
}
