import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';

/// 테두리 상자 안에 가운데 맞춘 안내 글(웹의 notice 상자). 아직 안 찾음 · 결과 없음 안내에 씁니다.
class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, required this.message, this.child});
  final String message;
  final Widget? child; // 글 아래에 붙일 버튼 등

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.nightLine),
        borderRadius: BorderRadius.circular(AppRadius.soft),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.ash, height: 1.5),
          ),
          if (child != null) ...[const SizedBox(height: 16), child!],
        ],
      ),
    );
  }
}

/// 불러오는 중. 진행 표시 + 안내 글.
class LoadingBox extends StatelessWidget {
  const LoadingBox({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return NoticeBox(
      message: message,
      child: const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3)),
    );
  }
}

/// 불러오기 실패. 서버가 꺼져 있어도 앱이 죽지 않고 이 상자와 "다시 불러오기" 버튼을 보여 줍니다.
class ErrorBox extends StatelessWidget {
  const ErrorBox({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return NoticeBox(
      message: message,
      child: OutlinedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh, size: 18),
        label: Text(context.strings.soolRetry),
      ),
    );
  }
}

/// 목록 끝의 "더 보기"(관리자 찾기 목록, 커서 기반). 다음 쪽이 없으면 아무것도 그리지 않고, 실패하면 까닭을 위에 보여 줍니다.
class MoreButton extends StatelessWidget {
  const MoreButton({
    super.key,
    required this.hasMore,
    required this.loading,
    required this.error,
    required this.onMore,
    required this.label,
    required this.loadingLabel,
  });
  final bool hasMore;
  final bool loading;
  final String? error;
  final VoidCallback onMore;
  final String label;
  final String loadingLabel;

  @override
  Widget build(BuildContext context) {
    if (!hasMore && error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (error != null) ...[
            Text(error!, style: const TextStyle(color: AppColors.amber)),
            const SizedBox(height: 8),
          ],
          if (hasMore) OutlinedButton(onPressed: loading ? null : onMore, child: Text(loading ? loadingLabel : label)),
        ],
      ),
    );
  }
}

/// 넓은 화면(태블릿 · 크롬)에서 내용이 너무 퍼지지 않게 가운데로 모아 줍니다.
class CenteredBody extends StatelessWidget {
  const CenteredBody({super.key, required this.child, this.maxWidth = 1100});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// 칸 머리: 작은 윗글(선택) + 제목 + 한 줄 설명.
class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.title, required this.lead, this.eyebrow, this.big = false});
  final String title;
  final String lead;
  final String? eyebrow;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[Text(eyebrow!, style: AppText.eyebrow), const SizedBox(height: 8)],
        Text(title, style: big ? AppText.heroTitle : AppText.section),
        const SizedBox(height: 8),
        Text(lead, style: AppText.lead),
      ],
    );
  }
}
