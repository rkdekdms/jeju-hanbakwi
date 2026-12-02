import 'package:flutter/material.dart';

import '../brand.dart';
import '../controllers/age_gate_controller.dart';
import '../theme.dart';

/// 앱 입구의 나이 확인(웹 AgeGate). 앱을 켤 때마다 묻습니다(답을 저장하지 않음).
/// 확인 전에는 [child](본문)를 아예 만들지 않으므로, 뒤에서 서버를 부르지도 않습니다.
/// "예" → 본문 / "아니요" → 볼 수 없다는 안내 + 잘못 눌렀을 때 다시 답하기.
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
    return ListenableBuilder(
      listenable: _gate,
      builder: (context, _) {
        if (_gate.status == AgeGateStatus.ok) return widget.child;
        final asking = _gate.status == AgeGateStatus.ask;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        Brand.name,
                        style: TextStyle(fontSize: 22, letterSpacing: 3, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        asking ? Brand.ageQuestion : Brand.ageDeclinedTitle,
                        textAlign: TextAlign.center,
                        style: AppText.title,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        asking ? Brand.ageBody : Brand.ageDeclinedBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: AppColors.ash, height: 1.6),
                      ),
                      const SizedBox(height: 40),
                      if (asking) ...[
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(onPressed: _gate.confirm, child: const Text(Brand.ageYes)),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(onPressed: _gate.decline, child: const Text(Brand.ageNo)),
                        ),
                      ] else
                        TextButton(
                          onPressed: _gate.retry,
                          style: TextButton.styleFrom(foregroundColor: AppColors.ash),
                          child: const Text(Brand.ageRetry),
                        ),
                      const SizedBox(height: 40),
                      const Text(Brand.learningNotice, style: TextStyle(fontSize: 12, color: AppColors.ash)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
