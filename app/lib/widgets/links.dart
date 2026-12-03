import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_scope.dart';
import '../experiences.dart' show telUri;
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

/// 지도 앱 주소([app])를 먼저 열어 보고, 앱이 없어 못 열면 같은 곳의 웹 주소([web])를 엽니다.
/// canLaunchUrl 로 미리 묻지 않는 까닭: 안드로이드 11 부터는 묻는 데에도 manifest 등록이 필요하지만,
/// launchUrl 은 받을 앱이 없으면 false 를 돌려주거나 예외를 내므로 그것만 보면 충분합니다.
Future<void> openAppOrWeb(BuildContext context, Uri app, Uri web) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final s = context.strings; // 여는 동안 화면이 닫힐 수 있어 미리 꺼내 둡니다
  for (final uri in [app, web]) {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // 이 주소는 못 열었으니 다음 주소로 넘어갑니다
    }
  }
  messenger?.showSnackBar(SnackBar(content: Text(s.cannotOpen(web.toString()))));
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

/// 주소를 클립보드에 복사하는 작은 버튼. 누르면 2초 동안 "복사했어요"로 바뀝니다.
/// 내비 앱에 주소를 붙여 넣는 사람이 많아서 둡니다. 아래 창 위에서는 스낵바가 창에 가려 보이지 않아, 버튼 글 자체를 바꿉니다.
class CopyAddressButton extends StatefulWidget {
  const CopyAddressButton(this.address, {super.key});
  final String address;

  @override
  State<CopyAddressButton> createState() => _CopyAddressButtonState();
}

class _CopyAddressButtonState extends State<CopyAddressButton> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.address));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return TextButton.icon(
      onPressed: _copy,
      icon: Icon(_copied ? Icons.check : Icons.content_copy, size: 16),
      label: Text(_copied ? s.copiedAddress : s.copyAddress, style: const TextStyle(fontSize: 13)),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.amber,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

/// 양조장에 전화를 거는 작은 버튼. 번호를 그대로 보여 줘서, 누르기 전에 어디로 거는지 알 수 있게 합니다.
/// 누르면 전화 앱이 번호가 입력된 채로 열립니다(바로 걸리지는 않음).
class CallButton extends StatelessWidget {
  const CallButton(this.phone, {super.key});
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.strings.callPhone(phone),
      child: TextButton.icon(
        onPressed: () => openLink(context, telUri(phone)),
        icon: const Icon(Icons.call, size: 16),
        label: Text(phone, style: const TextStyle(fontSize: 13)),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.amber,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: const Size(0, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
