// "내 위치에서 가까운 양조장": 거리 계산 · 줄 세우기 · 거리 글자. 웹 web/src/lib/nearby.ts 와 같은 규칙입니다.
// 위치는 기기 안에서 거리 계산에만 쓰고 서버로 보내지 않습니다.
import 'dart:math' as math;

import 'sool_utils.dart';

typedef GeoPoint = ({double lat, double lng});

/// 가까운 순으로 몇 곳까지 보여 줄지
const nearbyLimit = 5;

/// 두 점 사이 직선거리(km). 지구를 반지름 6371km 공으로 보는 하버사인 공식. 길 따라 가는 거리는 아닙니다.
double distanceKm(GeoPoint a, GeoPoint b) {
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h =
      math.pow(math.sin(dLat / 2), 2) + math.cos(rad(a.lat)) * math.cos(rad(b.lat)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * 6371 * math.asin(math.sqrt(h));
}

/// 양조장을 가까운 순으로 줄 세워 앞에서 [limit] 곳만 돌려줍니다(같은 거리면 원래 순서).
List<({BreweryPin pin, double km})> nearestBreweries(List<BreweryPin> pins, GeoPoint here, {int limit = nearbyLimit}) {
  final list = [for (final p in pins) (pin: p, km: distanceKm(here, (lat: p.lat, lng: p.lng)))];
  mergeSort(list, compare: (a, b) => a.km.compareTo(b.km));
  return list.take(limit).toList();
}

/// List.sort 는 같은 값의 순서를 지키지 않을 수 있어, 웹과 같은 결과를 내려고 안정 정렬을 씁니다.
void mergeSort<T>(List<T> list, {required int Function(T a, T b) compare}) {
  if (list.length < 2) return;
  final mid = list.length ~/ 2;
  final left = list.sublist(0, mid), right = list.sublist(mid);
  mergeSort(left, compare: compare);
  mergeSort(right, compare: compare);
  var i = 0, j = 0, k = 0;
  while (i < left.length && j < right.length) {
    list[k++] = compare(right[j], left[i]) < 0 ? right[j++] : left[i++];
  }
  while (i < left.length) {
    list[k++] = left[i++];
  }
  while (j < right.length) {
    list[k++] = right[j++];
  }
}

/// 1km 안쪽은 10m 단위 "350m", 그 밖은 "2.4km", 100km 넘으면 "120km".
String formatKm(double km) {
  if (km < 1) return '${math.max(10, ((km * 1000) / 10).round() * 10)}m';
  if (km < 100) return '${km.toStringAsFixed(1)}km';
  return '${km.round()}km';
}

/// 제주도(마라도 · 우도 · 추자도 포함) 안인지 대략 봅니다. 밖이면 "제주 밖이라 멀어요" 안내를 붙입니다.
bool isInJeju(GeoPoint p) => p.lat >= 33.0 && p.lat <= 34.1 && p.lng >= 126.0 && p.lng <= 127.0;
