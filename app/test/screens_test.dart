// 화면 흐름을 서버 없이(FakeApi) 시험합니다: 나이 확인 → 지도 · 추천 · 경험하기, 그리고 서버가 꺼졌을 때.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';

import 'support.dart';

/// 휴대폰 크기(390 × 844)로 앱을 띄웁니다.
Future<void> pumpApp(WidgetTester tester, FakeApi api, {Size size = const Size(390, 844)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(TamraApp(api: api));
  await tester.pump();
}

/// 지금 보이는 탭의 목록(맨 바깥 스크롤). 입력칸도 스크롤을 가지고 있어서 어느 것을 굴릴지 정해 줍니다.
final Finder page = find.byType(Scrollable).first;

Future<void> passAgeGate(WidgetTester tester) async {
  await tester.tap(find.text(Brand.ageYes));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('나이 확인: 아니요 → 안내, 다시 답하기 → 질문, 예 → 지도', (tester) async {
    await pumpApp(tester, FakeApi());
    expect(find.text(Brand.ageQuestion), findsOneWidget);
    expect(find.text(Brand.title), findsNothing); // 확인 전에는 본문을 만들지 않음

    await tester.tap(find.text(Brand.ageNo));
    await tester.pump();
    expect(find.text(Brand.ageDeclinedTitle), findsOneWidget);

    await tester.tap(find.text(Brand.ageRetry));
    await tester.pump();
    expect(find.text(Brand.ageQuestion), findsOneWidget);

    await passAgeGate(tester);
    expect(find.text(Brand.title), findsOneWidget);
    expect(find.text(Brand.learningNotice), findsOneWidget);
    expect(find.text(Brand.name), findsOneWidget); // 맨 위 서비스 이름 줄
  });

  testWidgets('지도: 숫자 · 갈래 칩 · 진열장, 갈래를 누르면 목록이 준다', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);

    expect(find.text(Brand.heroCount(2, 3)), findsOneWidget);
    expect(find.text('전체 3'), findsOneWidget);
    expect(find.text('탁주 1'), findsOneWidget);
    expect(find.text('리큐르 0'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('감귤 막걸리'), 300);
    expect(find.text('오메기술'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('탁주 1'), -300);
    await tester.tap(find.text('탁주 1'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('감귤 막걸리'), 300);
    expect(find.text('오메기술'), findsNothing);

    await tester.scrollUntilVisible(find.text('리큐르 0'), -300);
    await tester.tap(find.text('리큐르 0'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(Brand.soolEmpty), 300);
    expect(find.text(Brand.soolEmpty), findsOneWidget);
  });

  testWidgets('지도: 진열장 카드를 누르면 아래 창에 자세한 카드, 닫기로 닫힘', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.scrollUntilVisible(find.text('귀감'), 300);
    await tester.ensureVisible(find.text('귀감')); // 아래 탭 막대에 가리지 않게 위로 올림
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    expect(find.text('증류주 · 25도 · 350ml'), findsOneWidget);
    expect(find.text('${Brand.soolAwards} 1건'), findsOneWidget);
    expect(find.text('제품 소개 글'), findsOneWidget); // 접혀 있을 때는 세 줄 요약

    await tester.tap(find.text(Brand.soolMore));
    await tester.pumpAndSettle();
    expect(find.text('특징 · 어울리는 음식'), findsWidgets);
    expect(find.text('제품 소개 글'), findsOneWidget); // 펼치면 요약은 숨고 "소개"에 한 번만

    await tester.tap(find.text(Brand.sheetClose));
    await tester.pumpAndSettle();
    expect(find.text('증류주 · 25도 · 350ml'), findsNothing);
  });

  testWidgets('즐겨찾기: 카드의 하트로 넣으면 즐겨찾기 칩에 모이고, 빼면 빈 안내', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    expect(find.text(Brand.favoriteChip(0)), findsOneWidget);

    await tester.scrollUntilVisible(find.text('귀감'), 300);
    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(Brand.favoriteAdd('귀감')));
    await tester.pumpAndSettle();
    expect(find.byTooltip(Brand.favoriteRemove('귀감')), findsOneWidget);
    await tester.tap(find.text(Brand.sheetClose));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text(Brand.favoriteChip(1)), -300, scrollable: page);
    await tester.ensureVisible(find.text(Brand.favoriteChip(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Brand.favoriteChip(1)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('귀감'), 300, scrollable: page);
    expect(find.text('오메기술'), findsNothing);
    expect(find.text('감귤 막걸리'), findsNothing);

    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(Brand.favoriteRemove('귀감')));
    await tester.tap(find.text(Brand.sheetClose));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(Brand.favoriteEmpty), 300, scrollable: page);
    expect(find.text(Brand.favoriteEmpty), findsOneWidget);
  });

  testWidgets('지도: 서버가 꺼져 있으면 오류 + 다시 불러오기 → 서버를 켜면 목록', (tester) async {
    final api = FakeApi(fail: true);
    await pumpApp(tester, api);
    await passAgeGate(tester);
    expect(find.textContaining('서버에 연결할 수 없어요'), findsOneWidget);

    api.fail = false;
    await tester.tap(find.text(Brand.soolRetry));
    await tester.pumpAndSettle();
    expect(find.text(Brand.heroCount(2, 3)), findsOneWidget);
  });

  testWidgets('추천: 예시 칩으로 음식 추천 → AI 추천 이유가 붙은 카드', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.text(Brand.pairingNav));
    await tester.pumpAndSettle();
    expect(find.text(Brand.pairingIdle), findsOneWidget);

    await tester.tap(find.text('치킨'));
    await tester.pumpAndSettle();
    expect(api.pairingCalls, ['치킨']);
    expect(find.text(Brand.pairingResult('치킨', 2)), findsOneWidget);
    expect(find.text('AI 추천 · 감귤 향이 산뜻해요'), findsOneWidget);
  });

  testWidgets('추천: 맞는 술이 없으면 결과 없음 문구', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.tap(find.text(Brand.pairingNav));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '아이스크림');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text(Brand.pairingEmpty('아이스크림')), findsOneWidget);
  });

  testWidgets('추천: 취향 세 개를 다 골라야 추천 받기가 켜지고, 결과에 이유가 보인다', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.text(Brand.pairingNav));
    await tester.pumpAndSettle();

    final button = find.widgetWithText(FilledButton, Brand.tasteButton);
    await tester.scrollUntilVisible(button, 300, scrollable: page);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(find.text(Brand.tasteNeedAll), findsOneWidget);

    for (final label in ['진하게', '깔끔담백한', '곡물 · 누룩']) {
      await tester.ensureVisible(find.textContaining(label));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(label));
      await tester.pump();
    }
    await tester.scrollUntilVisible(button, 300, scrollable: page);
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(api.tasteCalls.single.toQuery(), {'strength': 'strong', 'taste': 'clean', 'scent': 'grain'});
    await tester.scrollUntilVisible(find.text(Brand.tasteResult(1)), 300, scrollable: page);
    expect(find.text("도수 25도(진하게) · 소개 글에 '깔끔'"), findsOneWidget);
  });

  testWidgets('경험하기: 요약 줄과 체험 카드, 공식 안내 링크', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.tap(find.text(Brand.visitTitle).last);
    await tester.pumpAndSettle();
    expect(find.text('${Brand.visitCount(5, 3)} · ${Brand.visitChecked('2026-12-01')}'), findsOneWidget);
    expect(find.text('오메기술 빚기'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('쉰다리 · 고소리술 칵테일 체험'), 300);
    expect(find.text(Brand.visitSource), findsWidgets);
  });

  testWidgets('넓은 화면: 왼쪽 메뉴와 큰 카드(6개씩)', (tester) async {
    await pumpApp(tester, FakeApi(), size: const Size(1280, 900));
    await passAgeGate(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.scrollUntilVisible(find.text('제품 소개 글').first, 300);
    expect(find.text(Brand.soolMore), findsNWidgets(3)); // 큰 카드에만 있는 "자세히 보기"
  });
}
