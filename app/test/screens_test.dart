// 화면 흐름을 서버 없이(FakeApi) 시험합니다: 나이 확인 → 지도 · 추천 · 경험하기, 그리고 서버가 꺼졌을 때.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/widgets/site_footer.dart';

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
  await tester.tap(find.text(ko.ageYes));
  await tester.pumpAndSettle();
}

/// 언어 버튼(지구본)을 눌러 메뉴를 열고 [lang] 을 고릅니다.
/// 메뉴가 열리면 지금 언어 이름이 버튼과 메뉴에 두 번 보이므로, 나중에 그려진 메뉴 쪽(last)을 누릅니다.
Future<void> chooseLang(WidgetTester tester, AppLang lang) async {
  await tester.tap(find.byTooltip(Strings.langLabel));
  await tester.pumpAndSettle();
  await tester.tap(find.text(Strings.langName(lang)).last);
  await tester.pumpAndSettle();
}

/// 로고 그림: 화면 읽기 프로그램에 [name] 으로 읽히는 것.
Finder logoNamed(String name) =>
    find.byWidgetPredicate((w) => w is Semantics && w.properties.label == name && w.child is Image);

const ko = Strings.ko;
const en = Strings.en;

void main() {
  testWidgets('나이 확인: 아니요 → 안내, 다시 답하기 → 질문, 예 → 지도', (tester) async {
    await pumpApp(tester, FakeApi());
    expect(find.text(ko.ageQuestion), findsOneWidget);
    expect(find.text(ko.title), findsNothing); // 확인 전에는 본문을 만들지 않음

    await tester.tap(find.text(ko.ageNo));
    await tester.pump();
    expect(find.text(ko.ageDeclinedTitle), findsOneWidget);

    await tester.tap(find.text(ko.ageRetry));
    await tester.pump();
    expect(find.text(ko.ageQuestion), findsOneWidget);

    await passAgeGate(tester);
    expect(find.text(ko.title), findsOneWidget);
    expect(find.text(ko.learningNotice), findsOneWidget);
    expect(logoNamed(ko.name), findsOneWidget); // 맨 위 서비스 이름 줄(로고 그림)
  });

  testWidgets('지도: 숫자 · 갈래 칩 · 진열장, 갈래를 누르면 목록이 준다', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);

    expect(find.text(ko.heroCount(2, 3)), findsOneWidget);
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
    await tester.scrollUntilVisible(find.text(ko.soolEmpty), 300);
    expect(find.text(ko.soolEmpty), findsOneWidget);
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
    expect(find.text(ko.awardsCount(1)), findsOneWidget);
    expect(find.text('제품 소개 글'), findsOneWidget); // 접혀 있을 때는 세 줄 요약

    await tester.tap(find.text(ko.soolMore));
    await tester.pumpAndSettle();
    expect(find.text('특징 · 어울리는 음식'), findsWidgets);
    expect(find.text('제품 소개 글'), findsOneWidget); // 펼치면 요약은 숨고 "소개"에 한 번만

    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();
    expect(find.text('증류주 · 25도 · 350ml'), findsNothing);
  });

  testWidgets('즐겨찾기: 카드의 하트로 넣으면 즐겨찾기 칩에 모이고, 빼면 빈 안내', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    expect(find.text(ko.favoriteChip(0)), findsOneWidget);

    await tester.scrollUntilVisible(find.text('귀감'), 300);
    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ko.favoriteAdd('귀감')));
    await tester.pumpAndSettle();
    expect(find.byTooltip(ko.favoriteRemove('귀감')), findsOneWidget);
    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text(ko.favoriteChip(1)), -300, scrollable: page);
    await tester.ensureVisible(find.text(ko.favoriteChip(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.favoriteChip(1)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('귀감'), 300, scrollable: page);
    expect(find.text('오메기술'), findsNothing);
    expect(find.text('감귤 막걸리'), findsNothing);

    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ko.favoriteRemove('귀감')));
    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(ko.favoriteEmpty), 300, scrollable: page);
    expect(find.text(ko.favoriteEmpty), findsOneWidget);
  });

  testWidgets('지도: 서버가 꺼져 있으면 오류 + 다시 불러오기 → 서버를 켜면 목록', (tester) async {
    final api = FakeApi(fail: true);
    await pumpApp(tester, api);
    await passAgeGate(tester);
    expect(find.textContaining('서버에 연결할 수 없어요'), findsOneWidget);

    api.fail = false;
    await tester.tap(find.text(ko.soolRetry));
    await tester.pumpAndSettle();
    expect(find.text(ko.heroCount(2, 3)), findsOneWidget);
  });

  testWidgets('추천: 예시 칩으로 음식 추천 → AI 추천 이유가 붙은 카드', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    expect(find.text(ko.pairingIdle), findsOneWidget);

    await tester.tap(find.text('치킨'));
    await tester.pumpAndSettle();
    expect(api.pairingCalls, ['치킨']);
    expect(find.text(ko.pairingResult('치킨', 2)), findsOneWidget);
    expect(find.text('AI 추천 · 감귤 향이 산뜻해요'), findsOneWidget);
  });

  testWidgets('추천: 맞는 술이 없으면 결과 없음 문구', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '아이스크림');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text(ko.pairingEmpty('아이스크림')), findsOneWidget);
  });

  testWidgets('추천: 취향 세 개를 다 골라야 추천 받기가 켜지고, 결과에 이유가 보인다', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();

    final button = find.widgetWithText(FilledButton, ko.tasteButton);
    await tester.scrollUntilVisible(button, 300, scrollable: page);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(find.text(ko.tasteNeedAll), findsOneWidget);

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
    await tester.scrollUntilVisible(find.text(ko.tasteResult(1)), 300, scrollable: page);
    expect(find.text("도수 25도(진하게) · 소개 글에 '깔끔'"), findsOneWidget);
  });

  testWidgets('경험하기: 요약 줄과 체험 카드, 공식 안내 링크', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.tap(find.text(ko.visitTitle).last);
    await tester.pumpAndSettle();
    expect(find.text('${ko.visitCount(5, 3)} · ${ko.visitChecked('2026-12-01')}'), findsOneWidget);
    expect(find.text('오메기술 빚기'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('쉰다리 · 고소리술 칵테일 체험'), 300);
    expect(find.text(ko.visitSource), findsWidgets);
  });

  testWidgets('넓은 화면: 왼쪽 메뉴와 큰 카드(6개씩)', (tester) async {
    await pumpApp(tester, FakeApi(), size: const Size(1280, 900));
    await passAgeGate(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.scrollUntilVisible(find.text('제품 소개 글').first, 300);
    expect(find.text(ko.soolMore), findsNWidgets(3)); // 큰 카드에만 있는 "자세히 보기"
  });

  testWidgets('언어: 나이 확인에서 EN 을 누르면 영어 질문, 들어가면 영어 탭 이름 · 영어로 받은 술', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    expect(find.byTooltip(Strings.langLabel), findsOneWidget);
    await chooseLang(tester, AppLang.en);
    expect(find.text(en.ageQuestion), findsOneWidget);
    expect(find.text(ko.ageQuestion), findsNothing);

    await tester.tap(find.text(en.ageYes));
    await tester.pumpAndSettle();
    expect(find.text(en.mapNav), findsOneWidget); // 아래 탭 이름
    expect(find.text(en.title), findsOneWidget);
    expect(find.text('${en.groupName('탁주')} 1'), findsOneWidget); // 칩은 영어, 거르기 값은 한국어
    expect(api.langCalls, [AppLang.en]); // 처음부터 영어로 받음
  });

  testWidgets('언어: 맨 위 이름 줄의 버튼으로 바꾸면 문구가 바뀌고 술을 새 언어로 다시 받는다', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    expect(find.text(ko.mapNav), findsOneWidget);

    await chooseLang(tester, AppLang.en);
    expect(find.text(en.mapNav), findsOneWidget);
    expect(find.text(en.title), findsOneWidget);
    expect(find.text(ko.title), findsNothing);
    expect(logoNamed(ko.name), findsOneWidget); // 서비스 이름(로고)은 그대로
    expect(api.langCalls, [AppLang.ko, AppLang.en]);

    await chooseLang(tester, AppLang.ko);
    expect(find.text(ko.title), findsOneWidget);
    expect(api.langCalls, [AppLang.ko, AppLang.en, AppLang.ko]);
  });

  testWidgets('언어: 영어 음식 예시는 영어 이름을 보여 주고 서버에는 한국어 음식 이름을 보낸다', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await chooseLang(tester, AppLang.en);
    await tester.tap(find.text(en.ageYes));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.pairingNav));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Fried chicken')); // 영어 설명이 길어 아래로 밀림
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fried chicken'));
    await tester.pumpAndSettle();
    expect(api.pairingCalls, ['치킨']);
    expect(api.langCalls.last, AppLang.en);
    expect(find.text(en.pairingResult('치킨', 2)), findsOneWidget);
    expect(find.text('AI pick'), findsOneWidget); // 한국어 이유 대신 영어 꼬리표
    expect(find.textContaining('감귤 향이'), findsNothing);
  });

  testWidgets('언어: 메뉴에는 지금 언어에 체크, 아주 좁은 화면은 지구본만 보인다', (tester) async {
    await pumpApp(tester, FakeApi(), size: const Size(320, 700));
    expect(find.byTooltip(Strings.langLabel), findsOneWidget);
    expect(find.text(Strings.langName(AppLang.ko)), findsNothing); // 이름 줄이 넘치지 않게 글은 숨김

    await tester.tap(find.byTooltip(Strings.langLabel));
    await tester.pumpAndSettle();
    final items = tester.widgetList<CheckedPopupMenuItem<AppLang>>(find.byType(CheckedPopupMenuItem<AppLang>));
    expect({for (final i in items) i.value: i.checked}, {AppLang.ko: true, AppLang.en: false});
  });

  group('바닥글: 각 탭 맨 아래까지 내리면 회사 소개 · 음주 경고', () {
    // 끌기(drag)는 지도 탭 가운데의 지도가 받아 버리므로, 목록을 맨 끝으로 바로 옮깁니다.
    // 목록은 보이는 만큼만 만들어 끝 길이가 늘어날 수 있어, 더 늘지 않을 때까지 되풀이합니다.
    Future<void> scrollToEnd(WidgetTester tester) async {
      final position = tester.state<ScrollableState>(page).position;
      for (var i = 0; i < 10; i++) {
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        if (position.pixels == position.maxScrollExtent) break;
      }
    }

    Future<void> expectFooter(WidgetTester tester, Strings s) async {
      await scrollToEnd(tester);
      expect(find.byType(SiteFooter), findsOneWidget);
      final lastLine = s.footerCopyright;
      // 학습용 안내는 맨 위 띠에만: 바닥글 안에는 겹쳐 적지 않는다
      expect(
        find.descendant(of: find.byType(SiteFooter), matching: find.textContaining(s.learningNotice)),
        findsNothing,
      );
      final details = [s.footerAbout, s.footerTrade, s.footerHistory, '${s.footerCeo} · ${s.footerPlace}'];
      // 처음엔 접혀 있다: 회사 이름 · "회사 소개" 단추 · 경고 · © 만 보이고 자세한 소개는 없다
      for (final text in [s.footerCompany, s.footerMore, s.drinkWarning, lastLine]) {
        expect(find.text(text), findsOneWidget);
      }
      for (final text in details) {
        expect(find.text(text), findsNothing);
      }
      final closedHeight = tester.getSize(find.byType(SiteFooter)).height;

      // "회사 소개"를 누르면 펼쳐진다
      await tester.tap(find.text(s.footerMore));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      for (final text in details) {
        expect(find.text(text), findsOneWidget);
      }
      expect(tester.getSize(find.byType(SiteFooter)).height, greaterThan(closedHeight));
      // 차례: 회사 정보 → 음주 경고 → 맨 끝 ©
      expect(
        tester.getTopLeft(find.text(s.drinkWarning)).dy,
        greaterThan(tester.getTopLeft(find.text(s.footerHistory)).dy),
      );
      expect(tester.getTopLeft(find.text(lastLine)).dy, greaterThan(tester.getTopLeft(find.text(s.drinkWarning)).dy));
      // 맨 끝이 바닥글이다: 마지막 줄이 화면 안에 있고, 그 아래로는 목록이 더 없다
      final pageBottom = tester.getBottomLeft(page).dy;
      expect(tester.getBottomLeft(find.text(lastLine)).dy, lessThanOrEqualTo(pageBottom));
      expect(tester.getBottomLeft(find.byType(SiteFooter)).dy, moreOrLessEquals(pageBottom));

      // 한 번 더 누르면 다시 접힌다
      await tester.tap(find.text(s.footerMore));
      await tester.pumpAndSettle();
      expect(find.text(s.footerAbout), findsNothing);
    }

    testWidgets('지도 탭', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      await expectFooter(tester, ko);
    });

    testWidgets('추천 탭', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      await tester.tap(find.text(ko.pairingNav));
      await tester.pumpAndSettle();
      await expectFooter(tester, ko);
    });

    testWidgets('경험하기 탭', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      await tester.tap(find.text(ko.visitTitle).last);
      await tester.pumpAndSettle();
      await expectFooter(tester, ko);
    });

    testWidgets('영어로 바꾸면 바닥글도 영어(경험하기 탭)', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      await chooseLang(tester, AppLang.en);
      await tester.tap(find.text(en.visitTitle).last);
      await tester.pumpAndSettle();
      await expectFooter(tester, en);
      expect(find.text(ko.drinkWarning), findsNothing);
      expect(find.text(en.footerMore), findsOneWidget); // 다시 접힌 상태: 영어 "About us" 단추
    });
  });
}
