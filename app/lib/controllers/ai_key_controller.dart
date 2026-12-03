import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai_key.dart';
import 'safe_notifier.dart';

/// 내 Gemini API 키 · 기기 번호를 어디에 둘지. 앱은 기기 저장소, 테스트는 메모리를 씁니다.
abstract class AiKeyStorage {
  Future<String?> read(String name);
  Future<void> write(String name, String? value); // null 이면 지움
}

/// 메모리에만 두는 저장소(테스트용, 앱을 끄면 사라짐).
class MemoryAiKeyStorage implements AiKeyStorage {
  MemoryAiKeyStorage([Map<String, String>? values]) : _values = {...?values};
  final Map<String, String> _values;

  @override
  Future<String?> read(String name) async => _values[name];

  @override
  Future<void> write(String name, String? value) async => value == null ? _values.remove(name) : _values[name] = value;
}

/// 기기 저장소(shared_preferences). 키는 이 기기에만 두고 서버에는 저장하지 않습니다.
/// (학습용이라 이미 쓰는 shared_preferences 에 둡니다. 실제 서비스라면 암호화 저장소를 씁니다)
class DeviceAiKeyStorage implements AiKeyStorage {
  @override
  Future<String?> read(String name) async => (await SharedPreferences.getInstance()).getString(name);

  @override
  Future<void> write(String name, String? value) async {
    final prefs = await SharedPreferences.getInstance();
    value == null ? await prefs.remove(name) : await prefs.setString(name, value);
  }
}

/// AI 추천에 붙일 기기 번호와 내 키. 음식 추천(PairingController)과 키 칸(AiQuotaNote)이 함께 씁니다.
class AiKeyController extends ChangeNotifier with SafeNotifier {
  AiKeyController(this._storage);
  final AiKeyStorage _storage;

  static const deviceName = 'tamra_device_id';
  static const keyName = 'tamra_gemini_key';

  String? key; // 저장한 내 키(없으면 null)
  String? deviceId; // 무료 횟수를 세는 이 기기 번호. 저장소를 못 쓰면 null → 서버가 IP 로 셈

  /// 저장소에서 꺼냅니다. 기기 번호가 없으면 만들어 저장합니다. 실패해도 앱은 그대로 씁니다.
  Future<void> load() async {
    try {
      final savedDevice = await _storage.read(deviceName);
      final id = isDeviceId(savedDevice) ? savedDevice! : makeDeviceId();
      if (id != savedDevice) await _storage.write(deviceName, id);
      final savedKey = await _storage.read(keyName);
      if (isDisposed) return;
      deviceId = id;
      key = savedKey != null && isApiKeyShape(savedKey) ? savedKey : null;
      notifyListeners();
    } catch (_) {
      // 기기 저장소를 못 쓰는 경우(드묾): 번호 · 키 없이 보냅니다(서버가 IP 로 셈).
    }
  }

  /// 모양이 맞을 때만 저장하고 true.
  Future<bool> save(String input) async {
    final value = input.trim();
    if (!isApiKeyShape(value)) return false;
    key = value;
    notifyListeners();
    try {
      await _storage.write(keyName, value);
    } catch (_) {
      // 저장에 실패해도 이번 실행 동안은 씁니다.
    }
    return true;
  }

  Future<void> clear() async {
    key = null;
    notifyListeners();
    try {
      await _storage.write(keyName, null);
    } catch (_) {
      // 지우지 못해도 이번 실행에서는 키 없이 찾습니다.
    }
  }
}
