import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/sool_utils.dart';
import 'package:jeju_hanbakwi/theme.dart';
import 'package:jeju_hanbakwi/widgets/brewery_map.dart';

// 지도 +/− 버튼과 "제주도 밖으로 못 나가게" 한 제한을 확인합니다.
// 핀은 하나만 둬서 처음 확대 정도(12)가 늘 같게 합니다.
Future<void> pumpMap(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      home: Scaffold(
        body: SizedBox(
          width: 400,
          height: 360,
          child: BreweryMap(
            pins: [
              BreweryPin(
                key: 'p1',
                name: '시험 양조장',
                lat: 33.5,
                lng: 126.5,
                precision: '건물',
                address: '제주시',
                sools: const [],
              ),
            ],
            selectedKey: null,
            onSelect: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

// 지도 안쪽 위젯에서 지금 카메라(가운데 · 확대 정도)를 읽습니다.
MapCamera cameraOf(WidgetTester tester) => MapCamera.of(tester.element(find.byType(MarkerLayer)));

void main() {
  testWidgets('+ 를 누르면 확대, − 를 누르면 축소된다', (tester) async {
    await pumpMap(tester);
    final start = cameraOf(tester).zoom;

    await tester.tap(find.byTooltip(Strings.ko.mapZoomIn));
    await tester.pump();
    expect(cameraOf(tester).zoom, start + 1);

    await tester.tap(find.byTooltip(Strings.ko.mapZoomOut));
    await tester.pump();
    expect(cameraOf(tester).zoom, start);
  });

  testWidgets('+/− 버튼은 40 크기로 작게 보인다(지도를 덜 가리게)', (tester) async {
    await pumpMap(tester);
    final size = tester.getSize(find.byTooltip(Strings.ko.mapZoomIn));
    expect(size, const Size(40, 40));
  });

  testWidgets('− 를 아무리 눌러도 9 아래로 줄지 않는다(제주도 밖이 너무 보이지 않게)', (tester) async {
    await pumpMap(tester);
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byTooltip(Strings.ko.mapZoomOut));
      await tester.pump();
    }
    expect(cameraOf(tester).zoom, 9);
  });

  testWidgets('핀을 누르면 창에 "술만 보기"와 네이버 · 카카오 길찾기 버튼이 보인다', (tester) async {
    await pumpMap(tester);
    await tester.tap(find.text('0')); // 핀 안의 숫자(술 0가지)
    await tester.pumpAndSettle();

    expect(find.text(Strings.ko.mapOnlyThis), findsOneWidget);
    expect(find.text(Strings.ko.mapNaverDirections), findsOneWidget);
    expect(find.text(Strings.ko.mapKakaoDirections), findsOneWidget);
    expect(find.byIcon(Icons.directions), findsNWidgets(2));
  });

  testWidgets('좁은 화면(320)에서도 길찾기 버튼이 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMap(tester);
    await tester.tap(find.text('0')); // 핀 안의 숫자(술 0가지)
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(Strings.ko.mapKakaoDirections), findsOneWidget);
  });

  testWidgets('지도를 멀리 끌어도 가운데가 제주도 둘레를 벗어나지 않는다', (tester) async {
    await pumpMap(tester);
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(FlutterMap), const Offset(400, 400));
      await tester.pump();
    }
    final center = cameraOf(tester).center;
    expect(center.latitude, inInclusiveRange(32.95, 33.75));
    expect(center.longitude, inInclusiveRange(125.95, 127.05));
  });
}
