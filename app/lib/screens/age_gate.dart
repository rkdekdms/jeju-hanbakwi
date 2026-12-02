import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/age_gate_controller.dart';
import '../theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/language_switch.dart';

/// 앱 입구의 나이 확인(웹 AgeGate). 앱을 켤 때마다 묻습니다(답을 저장하지 않음).
/// 확인 전에는 [child](본문)를 아예 만들지 않으므로, 뒤에서 서버를 부르지도 않습니다.
/// "예" → 본문 / "아니요" → 볼 수 없다는 안내 + 잘못 눌렀을 때 다시 답하기.
/// 오른쪽 위 언어 버튼: 한국어를 못 읽는 방문객도 질문을 읽고 답할 수 있게, 들어오기 전에 바꿀 수 있습니다.
class AgeGate extends StatefulWidget {
  const AgeGate({super.key, required this.child});
  final Widget child;

  @override
  State<AgeGate> createState() => _AgeGateState();
}

class _AgeGateState extends State<AgeGate> {
  final _gate = AgeGateController();

  @override
  void dispose() {
    _gate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ListenableBuilder(
      listenable: _gate,
      builder: (context, _) {
        if (_gate.status == AgeGateStatus.ok) return widget.child;
        final asking = _gate.status == AgeGateStatus.ask;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.topRight,
                  child: Padding(padding: EdgeInsets.fromLTRB(16, 8, 12, 0), child: LanguageSwitch()),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const BrandLogo(height: 72),
                            const SizedBox(height: 36),
                            Text(
                              asking ? s.ageQuestion : s.ageDeclinedTitle,
                              textAlign: TextAlign.center,
                              style: AppText.title,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              asking ? s.ageBody : s.ageDeclinedBody,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 14, color: AppColors.ash, height: 1.6),
                            ),
                            const SizedBox(height: 40),
                            if (asking) ...[
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(onPressed: _gate.confirm, child: Text(s.ageYes)),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(onPressed: _gate.decline, child: Text(s.ageNo)),
                              ),
                            ] else
                              TextButton(
                                onPressed: _gate.retry,
                                style: TextButton.styleFrom(foregroundColor: AppColors.ash),
                                child: Text(s.ageRetry),
                              ),
                            const SizedBox(height: 40),
                            Text(
                              s.learningNotice,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: AppColors.ash),
                            ),
                            // 술을 다루는 앱이라 들어올 때 음주 경고 문구를 보여 줍니다.
                            // (탭 화면마다 붙이면 무거워 보여, 입구와 ⓘ 회사 소개 창에만 둡니다)
                            const SizedBox(height: 16),
                            Text(
                              s.drinkWarning,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: AppColors.ash, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
