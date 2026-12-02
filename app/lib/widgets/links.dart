import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_scope.dart';
import '../theme.dart';

/// 링크(출처 · 홈페이지 · 공식 안내 · 전화)를 바깥 앱으로 엽니다. 열지 못하면 화면 아래에 안내만 띄웁니다.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final s = context.strings; // 링크를 여는 동안 화면이 닫힐 수 있어 미리 꺼내 둡니다
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
  }
  if (!ok) messenger?.showSnackBar(SnackBar(content: Text(s.cannotOpen(url))));
}

/// 눌러서 여는 글자 링크(감귤빛).
class LinkText extends StatelessWidget {
  const LinkText(this.label, {super.key, required this.url, this.fontSize = 14});
  final String label;
  final String url;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openLink(context, url),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          label,
          style: TextStyle(fontSize: fontSize, color: AppColors.amber),
        ),
      ),
    );
  }
}

/// 사진 위 왼쪽 아래에 붙이는 작은 출처 꼬리표. [url] 이 있으면 눌러서 원본을 엽니다. Stack 안에서 씁니다.
class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.label, {super.key, this.url});
  final String label;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.night.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.ivoryMuted)),
    );
    final link = url;
    return Positioned(
      left: 10,
      bottom: 10,
      right: 10,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: link == null ? badge : GestureDetector(onTap: () => openLink(context, link), child: badge),
      ),
    );
  }
}
