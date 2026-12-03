import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
                phone: '064-767-9800',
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

  testWidgets('핀을 누르면 창에 "술만 보기"와 길찾기 제목 · 네이버 · 카카오 버튼(N · K 표시)이 보인다', (tester) async {
    await pumpMap(tester);
    await tester.tap(find.text('0')); // 핀 안의 숫자(술 0가지)
    await tester.pumpAndSettle();

    expect(find.text(Strings.ko.mapOnlyThis), findsOneWidget);
    expect(find.text(Strings.ko.directionsLabel), findsOneWidget);
    expect(find.text(Strings.ko.directionsNaver), findsOneWidget);
    expect(find.text(Strings.ko.directionsKakao), findsOneWidget);
    expect(find.text('N'), findsOneWidget);
    expect(find.text('K'), findsOneWidget);
    // 버튼 글은 짧아도 툴팁 · 화면 읽기에는 뜻을 다 알려 준다
    expect(find.byTooltip(Strings.ko.directionsNaverA11y), findsOneWidget);
    expect(find.byTooltip(Strings.ko.directionsKakaoA11y), findsOneWidget);
    expect(find.bySemanticsLabel(Strings.ko.directionsNaverA11y), findsOneWidget);
  });

  testWidgets('창 너비 400: 길찾기 두 버튼이 같은 너비로 한 줄에 나란히', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMap(tester);
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();

    final naver = find.ancestor(of: find.text(Strings.ko.directionsNaver), matching: find.byType(OutlinedButton));
    final kakao = find.ancestor(of: find.text(Strings.ko.directionsKakao), matching: find.byType(OutlinedButton));
    expect(tester.getSize(naver).width, tester.getSize(kakao).width);
    expect(tester.getTopLeft(naver).dy, tester.getTopLeft(kakao).dy);
    expect(tester.getTopLeft(kakao).dx - tester.getTopRight(naver).dx, 8);
  });

  testWidgets('좁은 화면(320): 길찾기 버튼이 위아래로 쌓이고 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMap(tester);
    await tester.tap(find.text('0')); // 핀 안의 숫자(술 0가지)
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final naver = find.ancestor(of: find.text(Strings.ko.directionsNaver), matching: find.byType(OutlinedButton));
    final kakao = find.ancestor(of: find.text(Strings.ko.directionsKakao), matching: find.byType(OutlinedButton));
    expect(tester.getTopLeft(kakao).dy, greaterThan(tester.getBottomLeft(naver).dy));
    expect(tester.getSize(naver).width, tester.getSize(kakao).width);
    expect(tester.getSize(naver).width, 320 - 24 * 2); // 창 안쪽을 꽉 채움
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

  testWidgets('창의 "주소 복사"를 누르면 주소가 클립보드에 들어가고 버튼 글이 "복사했어요"로 바뀐다', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpMap(tester);
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(Strings.ko.copyAddress));
    await tester.pump();
    expect(copied, '제주시');
    expect(find.text(Strings.ko.copiedAddress), findsOneWidget);
    await tester.pump(const Duration(seconds: 2)); // 2초 뒤 원래 글로
    expect(find.text(Strings.ko.copyAddress), findsOneWidget);
  });

  testWidgets('창에 전화 버튼: 번호를 보여 주고, 툴팁에 "전화 걸기"를 알린다', (tester) async {
    await pumpMap(tester);
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();

    expect(find.text('064-767-9800'), findsOneWidget);
    expect(find.byTooltip(Strings.ko.callPhone('064-767-9800')), findsOneWidget);
  });

  testWidgets('핀을 누르면 그 자리로 다가간다(확대 14, 가운데 = 핀)', (tester) async {
    await pumpMap(tester);
    expect(cameraOf(tester).zoom, 12); // 핀 하나일 때 처음 확대 정도
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();
    final camera = cameraOf(tester);
    expect(camera.zoom, 14);
    expect(camera.center.latitude, closeTo(33.5, 1e-6));
    expect(camera.center.longitude, closeTo(126.5, 1e-6));
  });
}
