import 'package:flutter/foundation.dart';

enum AgeGateStatus { ask, declined, ok }

/// 나이 확인 상태. 답을 기기에 저장하지 않으므로, 앱을 새로 켤 때마다 다시 묻습니다(웹과 같음).
class AgeGateController extends ChangeNotifier {
  AgeGateStatus status = AgeGateStatus.ask;

  void confirm() => _set(AgeGateStatus.ok);
  void decline() => _set(AgeGateStatus.declined);
  void retry() => _set(AgeGateStatus.ask);

  void _set(AgeGateStatus next) {
    status = next;
    notifyListeners();
  }
}
