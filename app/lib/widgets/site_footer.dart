import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import 'brand_logo.dart';
import 'state_views.dart';

/// 각 탭 스크롤 맨 끝의 바닥글. 술 브랜드 사이트에서 흔한 차례:
/// 회사 정보(로고 · 소개 · 대표 · 주소) → 음주 경고 → 맨 끝 ©. (학습용 안내는 맨 위 띠에 있음)
/// 휴대폰은 좁아 다 펼치면 글이 너무 많아 보여서, 회사 정보는 "회사 소개 ⌄" 로 접어 둡니다
/// (쇼핑 앱들의 "사업자 정보 ⌄" 와 같은 방식). 음주 경고는 늘 보여야 해서 접지 않습니다.
/// 웹은 넓어서 SiteFooter.tsx 가 처음부터 다 펼쳐 보여 줍니다(내용은 같음).
/// 자료 출처는 지도 탭 아래에 따로 있어 여기에는 겹쳐 적지 않습니다.
/// 탭 목록의 좌우 여백 밖까지 띠가 닿도록, 화면 쪽에서 여백 없이 목록 맨 끝에 붙입니다.
class SiteFooter extends StatefulWidget {
  const SiteFooter({super.key});

  @override
  State<SiteFooter> createState() => _SiteFooterState();
}

class _SiteFooterState extends State<SiteFooter> {
  // 경고 · 맨 끝 줄: 회사 정보보다 한 단계 작은 글.
  static const _fine = TextStyle(fontSize: 12, color: AppColors.ash, height: 1.5);

  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.nightRaised,
        border: Border(top: BorderSide(color: AppColors.nightLine)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 회사 이름 줄 전체가 펼치기 단추입니다(손가락으로 누르기 쉽게 높이 48).
            Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                onTap: () => setState(() => _open = !_open),
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      const BrandLogo(height: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.footerCompany,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ivory),
                        ),
                      ),
                      Text(s.footerMore, style: AppText.small),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.expand_more, size: 20, color: AppColors.ash),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: _open
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.footerAbout, style: AppText.small),
                          Text(s.footerTrade, style: AppText.small),
                          const SizedBox(height: 12),
                          Text('${s.footerCeo} · ${s.footerPlace}', style: AppText.small),
                          Text(s.footerHistory, style: AppText.small),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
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
