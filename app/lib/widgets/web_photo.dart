import 'package:flutter/material.dart';

import '../config.dart';
import '../sool_utils.dart';
import '../theme.dart';

/// 웹이 가진 사진("/images/…")을 [Config.webUrl] 에서 받아 보여 줍니다.
/// 사진 파일은 웹에 있고(상품 사진 · 공식 사진은 git 에 없음), 웹이 꺼져 있거나 파일이 없으면 [fallback] 을 보여 줍니다.
class WebPhoto extends StatelessWidget {
  const WebPhoto({
    super.key,
    required this.path,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.onError,
  });
  final String? path;
  final Widget fallback;
  final BoxFit fit;
  final String? semanticLabel;

  /// 사진을 못 불러왔을 때 알려 줍니다(그림을 다 그린 뒤에 부르므로 여기서 setState 를 해도 됩니다).
  final VoidCallback? onError;

  @override
  Widget build(BuildContext context) {
    final url = webAssetUrl(path, Config.webUrl);
    if (url == null) return fallback;
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: semanticLabel,
      // 크롬 실행에서는 웹 서버가 CORS 머리글을 주지 않아도 <img> 로 그리도록 합니다.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const ColoredBox(color: AppColors.nightRaised),
      errorBuilder: (context, error, stack) {
        final notify = onError;
        if (notify != null) WidgetsBinding.instance.addPostFrameCallback((_) => notify());
        return fallback;
      },
    );
  }
}

/// 사진을 하나도 못 불러왔을 때: 어두운 바탕에 글자 하나(갈래 이름이나 곳 이름).
class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder(this.label, {super.key, this.fontSize = 22});
  final String label;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.nightRaised,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: fontSize, color: AppColors.ash, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

/// 누끼(배경을 지운) 상품 사진 뒤에 까는 은은한 빛(웹 .tamra-bottle-stage).
class BottleStage extends StatelessWidget {
  const BottleStage({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, 0.1),
          radius: 0.7,
          colors: [AppColors.ivory.withValues(alpha: 0.14), AppColors.nightRaised],
        ),
      ),
      child: child,
    );
  }
}
