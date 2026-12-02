import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'brand.dart';
import 'screens/age_gate.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

/// 앱의 뿌리: (나이 확인) → 탭 틀. api 를 밖에서 받으므로 테스트에서 가짜를 넣을 수 있습니다.
class TamraApp extends StatelessWidget {
  const TamraApp({super.key, required this.api});
  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: api,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // 나이 확인을 맨 바깥에 두어서, 어느 탭보다 먼저 묻습니다.
        home: const AgeGate(child: HomeShell()),
      ),
    );
  }
}
