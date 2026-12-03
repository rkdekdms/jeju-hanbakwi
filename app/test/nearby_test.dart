// 내 위치에서 가까운 양조장: 순수 함수(nearby.dart, 웹 nearby.test.ts 와 같은 경우) · 컨트롤러 · 지도 탭 화면.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/nearby_controller.dart';
import 'package:jeju_hanbakwi/nearby.dart';
import 'package:jeju_hanbakwi/sool_utils.dart';

import 'support.dart';

const ko = Strings.ko;
const GeoPoint jejuCityHall = (lat: 33.4996, lng: 126.5312);
const GeoPoint seogwipoCityHall = (lat: 33.2541, lng: 126.5601);

BreweryPin pin(String key, double lat, double lng) =>
    BreweryPin(key: key, name: key, lat: lat, lng: lng, precision: '', address: '', sools: []);

/// 정해 둔 위치를 돌려주거나, 정해 둔 오류를 던지는 가짜 위치
class FakeLocator implements Locator {
  FakeLocator([this.here = jejuCityHall, this.error]);
  GeoPoint here;
  Object? error;
  int calls = 0;

  @override
  Future<GeoPoint> locate() async {
    calls++;
    if (error != null) throw error!;
    return here;
  }
}

void main() {
  group('nearby.dart', () {
    test('distanceKm: 같은 점은 0, 제주시청 ↔ 서귀포시청은 직선 약 27km', () {
      expect(distanceKm(jejuCityHall, jejuCityHall), 0);
      expect(distanceKm(jejuCityHall, seogwipoCityHall), inInclusiveRange(26, 28.5));
    });

    test('nearestBreweries: 가까운 순, limit 곳까지, 없으면 빈 목록', () {
      final pins = [pin('서귀포', 33.25, 126.56), pin('제주시', 33.5, 126.53), pin('성산', 33.46, 126.93)];
      expect([for (final x in nearestBreweries(pins, jejuCityHall)) x.pin.key], ['제주시', '서귀포', '성산']);
      expect(nearestBreweries(pins, jejuCityHall, limit: 2), hasLength(2));
      expect(nearestBreweries([], jejuCityHall), isEmpty);
    });

    test('mergeSort: 같은 값은 원래 순서를 지킨다', () {
      final list = [(k: 'a', v: 2), (k: 'b', v: 1), (k: 'c', v: 2), (k: 'd', v: 1)];
      mergeSort(list, compare: (x, y) => x.v.compareTo(y.v));
      expect([for (final x in list) x.k], ['b', 'd', 'a', 'c']);
    });

    test('formatKm: 1km 안은 10m 단위, 100km 까지 소수 한 자리, 그 위는 정수', () {
      expect(formatKm(0.347), '350m');
      expect(formatKm(0.001), '10m');
      expect(formatKm(2.44), '2.4km');
      expect(formatKm(452.6), '453km');
    });

    test('isInJeju: 제주시 · 서귀포 · 우도는 안, 서울은 밖', () {
      expect(isInJeju(jejuCityHall), isTrue);
      expect(isInJeju(seogwipoCityHall), isTrue);
      expect(isInJeju((lat: 33.5, lng: 126.95)), isTrue);
      expect(isInJeju((lat: 37.5665, lng: 126.978)), isFalse);
    });
  });

  group('NearbyController', () {
    test('찾으면 ready + 위치, 닫으면 처음으로', () async {
      final c = NearbyController(FakeLocator());
      await c.locate();
      expect((c.status, c.here), (NearbyStatus.ready, jejuCityHall));
      c.reset();
      expect((c.status, c.here), (NearbyStatus.idle, null));
    });

    test('거절은 denied, 그 밖의 실패는 unavailable', () async {
      final denied = NearbyController(FakeLocator(jejuCityHall, const LocationDenied()));
      await denied.locate();
      expect(denied.status, NearbyStatus.denied);
      final off = NearbyController(FakeLocator(jejuCityHall, const LocationUnavailable()));
      await off.locate();
      expect(off.status, NearbyStatus.unavailable);
    });
  });

  group('지도 탭', () {
    // 양조장 세 곳: 제주시(가까움) · 서귀포 · 성산(멂)
    final api = FakeApi(
      sools: [
        soolJson(id: 'jeju-101', name: '서귀포 술', brewery: '서귀포양조', lat: 33.25, lng: 126.56),
        soolJson(id: 'jeju-102', name: '제주시 술', brewery: '제주시양조', lat: 33.5, lng: 126.53),
        soolJson(id: 'jeju-103', name: '성산 술', brewery: '성산양조', lat: 33.46, lng: 126.93),
      ],
    );

    Future<FakeLocator> open(WidgetTester tester, FakeLocator locator) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(TamraApp(api: api, locator: locator));
      await tester.pump();
      await tester.tap(find.text(ko.ageYes));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(ko.nearbyButton), 300, scrollable: find.byType(Scrollable).first);
      // 아래 탭 막대에 가리지 않게 화면 가운데로
      await Scrollable.ensureVisible(tester.element(find.text(ko.nearbyButton)), alignment: 0.5);
      await tester.pumpAndSettle();
      return locator;
    }

    testWidgets('화면을 열 때는 묻지 않고, 버튼을 누르면 가까운 순 목록 → 누르면 그 양조장 선택', (tester) async {
      final locator = await open(tester, FakeLocator());
      expect(locator.calls, 0);
      await tester.tap(find.text(ko.nearbyButton));
      await tester.pumpAndSettle();
      expect(locator.calls, 1);
      expect(find.text(ko.nearbyTitle), findsOneWidget);
      final names = tester.widgetList<Text>(find.textContaining('양조')).map((t) => t.data).toList();
      expect(names.indexOf('제주시양조'), lessThan(names.indexOf('서귀포양조')));
      expect(names.indexOf('서귀포양조'), lessThan(names.indexOf('성산양조')));
      expect(find.text(ko.nearbyOutside), findsNothing);

      await tester.tap(find.bySemanticsLabel(ko.nearbyPick('제주시양조', '120m')));
      await tester.pumpAndSettle();
      expect(find.text(ko.mapSelected('제주시양조'), skipOffstage: false), findsOneWidget);
    });

    testWidgets('거절하면 안내 + 다시 찾기', (tester) async {
      await open(tester, FakeLocator(jejuCityHall, const LocationDenied()));
      await tester.tap(find.text(ko.nearbyButton));
      await tester.pumpAndSettle();
      expect(find.text(ko.nearbyDenied), findsOneWidget);
      expect(find.text(ko.nearbyRetry), findsOneWidget);
    });

    testWidgets('제주 밖이면 "멀게 나와요" 안내', (tester) async {
      await open(tester, FakeLocator((lat: 37.5665, lng: 126.978)));
      await tester.tap(find.text(ko.nearbyButton));
      await tester.pumpAndSettle();
      expect(find.text(ko.nearbyOutside), findsOneWidget);
    });
  });
}
