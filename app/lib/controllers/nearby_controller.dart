import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../nearby.dart';

/// 위치를 거절했을 때
class LocationDenied implements Exception {
  const LocationDenied();
}

/// 위치 기능이 꺼져 있거나, 찾지 못했거나, 오래 걸렸을 때
class LocationUnavailable implements Exception {
  const LocationUnavailable();
}

/// 지금 위치를 한 번 읽는 곳. 테스트에서는 가짜로 바꿉니다.
abstract interface class Locator {
  /// 실패하면 [LocationDenied] 또는 [LocationUnavailable] 을 던집니다.
  Future<GeoPoint> locate();
}

/// 기기의 위치(geolocator). 양조장 거리는 대략이면 충분해서 낮은 정확도로 한 번만 읽습니다.
class DeviceLocator implements Locator {
  const DeviceLocator();

  @override
  Future<GeoPoint> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const LocationUnavailable();
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const LocationDenied();
    }
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)),
      );
      return (lat: pos.latitude, lng: pos.longitude);
    } catch (_) {
      throw const LocationUnavailable();
    }
  }
}

enum NearbyStatus { idle, loading, ready, denied, unavailable }

/// "내 위치에서 가까운 양조장" 상태. 버튼을 눌렀을 때만 위치를 묻고(화면을 열자마자 묻지 않게),
/// 위치는 이 기기 안에서 거리 계산에만 씁니다(저장 · 전송하지 않음).
class NearbyController extends ChangeNotifier {
  NearbyController(this._locator);
  final Locator _locator;

  NearbyStatus status = NearbyStatus.idle;
  GeoPoint? here;
  bool _disposed = false;

  Future<void> locate() async {
    status = NearbyStatus.loading;
    notifyListeners();
    try {
      here = await _locator.locate();
      status = NearbyStatus.ready;
    } on LocationDenied {
      status = NearbyStatus.denied;
    } catch (_) {
      status = NearbyStatus.unavailable;
    }
    if (!_disposed) notifyListeners(); // 묻는 사이 화면을 떠났으면 알리지 않습니다
  }

  void reset() {
    status = NearbyStatus.idle;
    here = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
