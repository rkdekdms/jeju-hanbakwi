import 'package:flutter/material.dart';

import '../app_scope.dart';

/// 탐라아라길 로고: 붓글씨 이름 위에 한라산 능선과 감귤빛 해.
/// 본문 글자와 달라 보이도록 그림(assets/images/logo.png)으로 둡니다. 웹 public/logo.png 와 같은 파일입니다.
/// 붓글씨 글꼴 파일을 앱에 넣는 대신 그림 한 장으로 해서 앱 크기를 거의 늘리지 않습니다.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 44});

  /// 그림 전체 높이(능선 + 글자). 글자는 이 높이의 60% 쯤입니다.
  final double height;

  static const asset = 'assets/images/logo.png';

  @override
  Widget build(BuildContext context) {
    // 화면 읽기 프로그램에는 그림 대신 서비스 이름을 읽어 줍니다.
    return Semantics(
      header: true,
      label: context.strings.name,
      child: Image.asset(asset, height: height, excludeFromSemantics: true),
    );
  }
}
