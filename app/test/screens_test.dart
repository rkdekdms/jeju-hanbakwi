// 화면 흐름을 서버 없이(FakeApi) 시험합니다: 나이 확인 → 지도 · 추천 · 경험하기, 그리고 서버가 꺼졌을 때.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/screens/admin_experiences_view.dart';
import 'package:jeju_hanbakwi/screens/visit_place_screen.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/cocktail_notes_controller.dart';

import 'package:jeju_hanbakwi/widgets/night_chip.dart';

import 'support.dart';

/// 휴대폰 크기(390 × 844)로 앱을 띄웁니다.
Future<void> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  Size size = const Size(390, 844),
}) async {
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

/// 아래 탭 줄 안의 글. 지도 탭 출처 표에도 "지도" 가 있어 탭 이름은 탭 줄 안에서만 찾습니다.
Finder inNavBar(String text) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(text));

/// 로고 그림: 화면 읽기 프로그램에 [name] 으로 읽히는 것.
Finder logoNamed(String name) => find.byElementPredicate((element) {
  final w = element.widget;
  return w is Semantics && w.properties.label == name && w.child is Image;
});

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

    expect(find.text(ko.heroBreweries(2)), findsOneWidget);
    expect(find.text(ko.heroSools(3)), findsOneWidget);
    expect(find.text('전체 3'), findsOneWidget);
    expect(find.text('${ko.groupName('탁주')} 1'), findsOneWidget);
    expect(find.text('리큐르 0'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('감귤 막걸리'), 300, scrollable: page);
    expect(find.text('오메기술'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('${ko.groupName('탁주')} 1'),
      -300,
      scrollable: page,
    );
    await tester.tap(find.text('${ko.groupName('탁주')} 1'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('감귤 막걸리'), 300, scrollable: page);
    expect(find.text('오메기술'), findsNothing);

    await tester.scrollUntilVisible(find.text('리큐르 0'), -300, scrollable: page);
    await tester.tap(find.text('리큐르 0'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(ko.soolEmpty),
      300,
      scrollable: page,
    );
    expect(find.text(ko.soolEmpty), findsOneWidget);
  });

  testWidgets('지도: 진열장 카드를 누르면 아래 창에 자세한 카드, 닫기로 닫힘', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.scrollUntilVisible(find.text('귀감'), 300, scrollable: page);
    await tester.ensureVisible(find.text('귀감')); // 아래 탭 막대에 가리지 않게 위로 올림
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    // 화면 가운데 창(Dialog)에 자세한 카드가 바로 펼쳐진 모양으로 나옵니다.
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('증류주 · 25도 · 350ml'), findsOneWidget);
    expect(find.text(ko.awardsCount(1)), findsOneWidget);
    expect(find.text('특징 · 어울리는 음식'), findsWidgets);
    expect(find.text('제품 소개 글'), findsOneWidget); // 세 줄 요약은 숨고 "소개"에 한 번만
    expect(find.text(ko.soolMore), findsNothing);

    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();
    expect(find.text('증류주 · 25도 · 350ml'), findsNothing);
  });

  testWidgets('지도: 술 창의 "이 양조장의 다른 술"을 누르면 그 술의 창으로 바뀐다', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.scrollUntilVisible(find.text('귀감'), 300, scrollable: page);
    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();

    // 시험 술 셋은 모두 같은 양조장(시트러스)이라, 귀감 창에는 나머지 둘이 나옵니다.
    expect(find.text(ko.soolSameBrewery), findsOneWidget);
    expect(find.widgetWithText(NightChip, '감귤 막걸리'), findsOneWidget);
    final other = find.widgetWithText(NightChip, '오메기술');
    await tester.ensureVisible(other);
    await tester.pumpAndSettle();
    await tester.tap(other);
    await tester.pumpAndSettle();
    expect(find.text('약주 · 13도 · 350ml'), findsOneWidget); // 오메기술 카드
    expect(find.text('증류주 · 25도 · 350ml'), findsNothing); // 귀감 창은 닫힘
  });

  testWidgets('지도: 검색창에 술 이름을 치면 그 술만, 맞는 것이 없으면 안내, ✕ 로 지우면 전부', (
    tester,
  ) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);

    await tester.enterText(find.byType(TextField), '귀감');
    await tester.pumpAndSettle();
    expect(find.text(ko.searchFound(1)), findsOneWidget);
    expect(
      find.text('귀감'),
      findsNWidgets(2),
    ); // 검색창 글 + 목록의 술(목록은 한 덩어리라 화면 밖이어도 만들어져 있음)
    expect(find.text('감귤 막걸리'), findsNothing);

    await tester.enterText(find.byType(TextField), '없는술');
    await tester.pumpAndSettle();
    expect(find.text(ko.searchEmpty('없는술')), findsOneWidget);

    await tester.tap(find.byTooltip(ko.searchClear));
    await tester.pumpAndSettle();
    expect(find.text(ko.searchFound(3)), findsNothing); // 검색어가 없으면 찾은 수 안내도 없음
    expect(find.text('감귤 막걸리'), findsOneWidget);
  });

  testWidgets('즐겨찾기: 카드의 하트로 넣으면 즐겨찾기 칩에 모이고, 빼면 빈 안내', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    expect(find.text(ko.favoriteChip(0)), findsOneWidget);

    await tester.scrollUntilVisible(find.text('귀감'), 300, scrollable: page);
    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ko.favoriteAdd('귀감')));
    await tester.pumpAndSettle();
    expect(find.byTooltip(ko.favoriteRemove('귀감')), findsOneWidget);
    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(ko.favoriteChip(1)),
      -300,
      scrollable: page,
    );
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
    await tester.scrollUntilVisible(
      find.text(ko.favoriteEmpty),
      300,
      scrollable: page,
    );
    expect(find.text(ko.favoriteEmpty), findsOneWidget);
  });

  testWidgets('내 별점: 창에서 별을 매기면 "내 별점 높은 순" 칩에 모이고, 같은 별을 다시 누르면 빈 안내', (
    tester,
  ) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    expect(find.text(ko.ratingChip(0)), findsOneWidget);

    await tester.scrollUntilVisible(find.text('귀감'), 300, scrollable: page);
    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ko.ratingStar(4)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();
    expect(find.text('★4'), findsOneWidget); // 진열장 작은 카드의 표시

    await tester.scrollUntilVisible(
      find.text(ko.ratingChip(1)),
      -300,
      scrollable: page,
    );
    await tester.ensureVisible(find.text(ko.ratingChip(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.ratingChip(1)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('귀감'), 300, scrollable: page);
    expect(find.text('오메기술'), findsNothing);
    expect(find.text(ko.ratingNote), findsOneWidget);

    await tester.ensureVisible(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('귀감'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ko.ratingStar(4)));
    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(ko.ratingEmpty),
      300,
      scrollable: page,
    );
    expect(find.text(ko.ratingEmpty), findsOneWidget);
  });

  testWidgets('지도: 서버가 꺼져 있으면 오류 + 다시 불러오기 → 서버를 켜면 목록', (tester) async {
    final api = FakeApi(fail: true);
    await pumpApp(tester, api);
    await passAgeGate(tester);
    expect(find.textContaining('서버에 연결할 수 없어요'), findsOneWidget);

    api.fail = false;
    await tester.tap(find.text(ko.soolRetry));
    await tester.pumpAndSettle();
    expect(find.text(ko.heroBreweries(2)), findsOneWidget);
    expect(find.text(ko.heroSools(3)), findsOneWidget);
  });

  testWidgets('관리자: ⓘ → 관리자 → 틀린 비밀번호 안내 → 맞으면 목록, 숨기기 → 숨김 표시', (
    tester,
  ) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);

    await tester.tap(find.byTooltip(ko.aboutOpen));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(AdminText.open));
    await tester.tap(find.text(AdminText.open));
    await tester.pumpAndSettle();
    expect(find.text(AdminText.title), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.text(AdminText.enter));
    await tester.pumpAndSettle();
    expect(find.text('관리자 비밀번호가 맞지 않아요.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), FakeApi.adminPassword);
    await tester.tap(find.text(AdminText.enter));
    await tester.pumpAndSettle();
    expect(find.text('오메기술'), findsOneWidget);
    expect(find.text(AdminText.count(3, 3)), findsOneWidget);

    await tester.tap(find.text(AdminText.hide).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AdminText.hide));
    await tester.pumpAndSettle();
    expect(find.text(AdminText.restore), findsOneWidget);
  });

  testWidgets('관리자: AI 비서 탭 → 시키기 → 계획 확인 → 오류 없는 일만 반영', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.byTooltip(ko.aboutOpen));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(AdminText.open));
    await tester.tap(find.text(AdminText.open));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), FakeApi.adminPassword);
    await tester.tap(find.text(AdminText.enter));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AdminText.tabs['ai']!));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('ai-text')),
      '오메기술 소개 다듬어 줘',
    );
    await tester.tap(find.text(AdminAiText.send));
    await tester.pumpAndSettle();
    expect(find.text('오메기술 소개 다듬기'), findsOneWidget);
    expect(
      find.textContaining('없는 술입니다.'),
      findsOneWidget,
    ); // 오류 있는 일은 반영하지 않음 표시
    expect(find.text(AdminAiText.apply(1)), findsOneWidget);

    await tester.tap(find.text(AdminAiText.apply(1)));
    await tester.pumpAndSettle();
    expect(api.aiApplied.map((a) => a.target), ['jeju-001']);
    expect(find.text(AdminAiText.doneNote), findsOneWidget);
  });

  testWidgets('관리자: 경험하기 체험 탭 → 4곳 → 고치기 저장 → 숨기기', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.byTooltip(ko.aboutOpen));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(AdminText.open));
    await tester.tap(find.text(AdminText.open));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), FakeApi.adminPassword);
    await tester.tap(find.text(AdminText.enter));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AdminText.tabs['experiences']!));
    await tester.pumpAndSettle();
    expect(find.text(AdminExperienceText.count(4, 4)), findsOneWidget);

    await tester.tap(find.text(AdminText.edit).at(1)); // 제주고소리술익는집
    await tester.pumpAndSettle();
    expect(find.text('gosori'), findsOneWidget); // 주소 이름은 보이되 고칠 수 없음
    await tester.enterText(find.byKey(const ValueKey('exp-name')), '고소리 체험관');
    // 편집 화면의 목록(입력칸 안의 가로 스크롤이 아니라)을 내려 저장 단추를 만들게 합니다.
    final editList = find
        .descendant(
          of: find.byType(AdminExperienceEditScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text(AdminText.save),
      300,
      scrollable: editList,
    );
    await tester.tap(find.text(AdminText.save));
    await tester.pumpAndSettle();
    expect(api.experienceSaves.single.slug, 'gosori');
    expect(api.experienceSaves.single.input['name'], '고소리 체험관');
    expect(find.text('고소리 체험관'), findsOneWidget);

    await tester.tap(find.text(AdminText.hide).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AdminText.hide));
    await tester.pumpAndSettle();
    expect(api.hiddenSlugs, {'gosori'});
    expect(find.text(AdminText.restore), findsOneWidget);
  });

  testWidgets('술 상담: 단추 → 챗봇 화면, 예시 질문 → 답과 술, 서버가 꺼져도 안내', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);

    await tester.tap(find.byTooltip(ko.chatOpen));
    await tester.pumpAndSettle();
    expect(find.text(ko.chatTitle), findsOneWidget);
    expect(find.text(ko.chatGreeting), findsOneWidget);

    await tester.tap(find.text(ko.chatExamples.first));
    await tester.pumpAndSettle();
    expect(find.text('${ko.chatExamples.first}에 대한 답이에요.'), findsOneWidget);
    expect(find.text('귀감'), findsOneWidget);

    api.fail = true;
    await tester.enterText(find.byType(TextField), '두 번째');
    await tester.pump(); // 글을 넣은 다음 그림에서 보내기 단추가 켜집니다
    await tester.tap(find.text(ko.chatSend));
    await tester.pumpAndSettle();
    expect(find.text(ko.soolRetry), findsOneWidget);
  });

  testWidgets('추천: 예시 칩으로 음식 추천 → AI 추천 이유가 붙은 카드', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.recommendByFood));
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
    await tester.tap(find.text(ko.recommendByFood));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '아이스크림');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text(ko.pairingEmpty('아이스크림')), findsOneWidget);
  });

  testWidgets('추천: 아무거나 타일 → 룰렛 돌리기 → 멈춘 술 카드와 다시 돌리기', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.recommendByRoulette));
    await tester.pumpAndSettle();
    expect(find.text(ko.rouletteLead), findsOneWidget);
    expect(find.text(ko.rouletteSpin), findsOneWidget);
    await tester.ensureVisible(find.text(ko.rouletteSpin));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.rouletteSpin));
    await tester.pump();
    expect(find.text(ko.rouletteSpinning), findsOneWidget); // 도는 동안 버튼은 잠깁니다
    await tester.pump(const Duration(seconds: 10)); // 타이머가 모두 끝나 멈춤
    await tester.pumpAndSettle();
    expect(find.text(ko.rouletteAgain), findsOneWidget);
  });

  testWidgets('추천: 홈 칵테일 칩을 누르면 제주 술 홈 칵테일(처음 3장, 더 보기로 6장)과 학습용 배합 안내', (
    tester,
  ) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.recommendByCocktail)); // 방법 칩: 홈 칵테일
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('고소리 토닉'), 300, scrollable: page);
    expect(find.text(ko.cocktailLead), findsOneWidget);
    expect(find.text('고소리술 1 · 토닉워터 3 · 얼음 · 레몬 슬라이스'), findsOneWidget);
    // 처음엔 3장만, "더 보기"를 누르면 6장 모두
    await tester.scrollUntilVisible(
      find.text(ko.cocktailNote),
      300,
      scrollable: page,
    );
    expect(find.text('연하 막걸리 라떼'), findsNothing);
    await tester.ensureVisible(find.text(ko.shelfMore(3, 6)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.shelfMore(3, 6)));
    await tester.pumpAndSettle();
    expect(find.text(ko.shelfMore(3, 6)), findsNothing);
    await tester.scrollUntilVisible(
      find.text('연하 막걸리 라떼'),
      300,
      scrollable: page,
    );
    expect(find.text('연하 막걸리 라떼'), findsOneWidget);
  });

  testWidgets('추천: 내 칵테일 노트 — 빈 칸이면 저장하지 않고, 저장된 노트는 카드로 보이며 지울 수 있다', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = MemoryNoteStorage(
      '[{"id":"a","soolId":"jeju-030","soolName":"고소리술","name":"나의 토닉","ingredients":"고소리술 1","rating":3}]',
    );
    await tester.pumpWidget(TamraApp(api: FakeApi(), noteStorage: storage));
    await tester.pump();
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.recommendByCocktail)); // 방법 칩: 홈 칵테일
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('나의 토닉'), 300, scrollable: page);
    expect(find.text(ko.notesBadge), findsOneWidget);

    // 새로 적기: 아무것도 고르지 않고 저장하면 바탕 술을 고르라는 안내
    await tester.ensureVisible(find.text(ko.notesAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.notesAdd));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(ko.notesSave));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.notesSave));
    await tester.pumpAndSettle();
    expect(find.text(ko.notesErrSool), findsOneWidget);
    await tester.tap(find.text(ko.notesCancel));
    await tester.pumpAndSettle();

    // 지우기: 확인 창에서 지우면 빈 안내가 보이고 저장소에서도 빠진다
    await tester.ensureVisible(find.text(ko.notesDelete));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.notesDelete));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(ko.notesDelete),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('나의 토닉'), findsNothing);
    expect(find.text(ko.notesEmpty), findsOneWidget);
    expect(await storage.read(), '[]');
  });

  testWidgets('추천: 선물 고르기 칩 → 받는 사람이 있어야 켜지고, 예시를 누르면 칸이 채워지고 결과가 보인다', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.recommendByGift));
    await tester.pumpAndSettle();

    expect(find.text(ko.giftIdle), findsOneWidget);
    final button = find.widgetWithText(FilledButton, ko.giftButton);
    expect(
      tester.widget<FilledButton>(button).onPressed,
      isNull,
    ); // 받는 사람이 비어 있음

    await tester.enterText(find.widgetWithText(TextField, ko.giftWho), '직장 상사');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);

    await tester.ensureVisible(find.text('부모님 환갑'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('부모님 환갑'));
    await tester.pumpAndSettle();
    expect(api.lastWish, '부모님 환갑, 예산 5만 원대, 순한 걸로');
    expect(find.text(ko.giftResult(1)), findsOneWidget);
    expect(find.text('순해서 선물로 좋아요'), findsOneWidget);
  });

  testWidgets('추천: 취향 세 개를 다 골라야 추천 받기가 켜지고, 결과에 이유가 보인다', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    await tester.tap(find.text(ko.pairingNav));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.recommendByTaste)); // 방법 칩: 취향으로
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
    expect(api.tasteCalls.single.toQuery(), {
      'strength': 'strong',
      'taste': 'clean',
      'scent': 'grain',
    });
    await tester.scrollUntilVisible(
      find.text(ko.tasteResult(1)),
      300,
      scrollable: page,
    );
    expect(find.text("도수 25도(진하게) · 소개 글에 '깔끔'"), findsOneWidget);
  });

  testWidgets('경험하기: 목록은 간단 카드, 누르면 자세히 보기(프로그램 · 편의 정보 · 로고)', (tester) async {
    await pumpApp(tester, FakeApi());
    await passAgeGate(tester);
    await tester.tap(find.text(ko.visitTitle).last);
    await tester.pumpAndSettle();
    expect(
      find.text('${ko.visitCount(8, 4)} · ${ko.visitChecked('2026-12-03')}'),
      findsOneWidget,
    );
    expect(find.text('성읍민속마을 체험공방'), findsWidgets); // 사진 자리(대체 그림)에도 이름이 있음
    // 목록에는 체험 종류 한 줄만 있고 프로그램 설명 · 로고는 없습니다.
    expect(find.textContaining('오메기술 빚기'), findsOneWidget);
    expect(find.textContaining('좁쌀 술인 오메기술'), findsNothing);
    expect(find.bySemanticsLabel(ko.visitInstagram), findsNothing);
    final open = find.text('${ko.visitPrograms(3)} →');
    await tester.scrollUntilVisible(open, 300, scrollable: page);
    // 아래 탭 막대에 가리지 않게 화면 가운데로 옮긴 뒤 누릅니다.
    Scrollable.ensureVisible(tester.element(open), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await tester.pumpAndSettle();
    // 자세히 보기: 제주샘주
    final detail = find
        .descendant(
          of: find.byType(VisitPlaceScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('칵테일 만들기'),
      300,
      scrollable: detail,
    );
    await tester.scrollUntilVisible(
      find.text('지원 불가(통역사와 함께 오면 가능)'),
      300,
      scrollable: detail,
    );
    expect(
      find.bySemanticsLabel(ko.visitInstagram),
      findsOneWidget,
    ); // 글자 대신 로고
    expect(find.text(ko.visitInstagram), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('${ko.visitPrograms(3)} →'), findsOneWidget);
  });

  testWidgets('넓은 화면: 왼쪽 메뉴와 큰 카드(6개씩)', (tester) async {
    await pumpApp(tester, FakeApi(), size: const Size(1280, 900));
    await passAgeGate(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('제품 소개 글').first,
      300,
      scrollable: page,
    );
    expect(find.text(ko.soolMore), findsNWidgets(3)); // 큰 카드에만 있는 "자세히 보기"
    // 자세히 보기 → 화면 가운데 창에 같은 술의 자세한 카드
    await tester.ensureVisible(find.text(ko.soolMore).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(ko.soolMore).first);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('특징 · 어울리는 음식'),
      ),
      findsWidgets,
    );
    await tester.tap(find.text(ko.sheetClose));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('언어: 나이 확인에서 EN 을 누르면 영어 질문, 들어가면 영어 탭 이름 · 영어로 받은 술', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    expect(find.byTooltip(Strings.langLabel), findsOneWidget);
    await chooseLang(tester, AppLang.en);
    expect(find.text(en.ageQuestion), findsOneWidget);
    expect(find.text(ko.ageQuestion), findsNothing);

    await tester.tap(find.text(en.ageYes));
    await tester.pumpAndSettle();
    expect(inNavBar(en.mapNav), findsOneWidget); // 아래 탭 이름
    expect(find.text(en.title), findsOneWidget);
    expect(
      find.text('${en.groupName('탁주')} 1'),
      findsOneWidget,
    ); // 칩은 영어, 거르기 값은 한국어
    expect(api.langCalls, [AppLang.en]); // 처음부터 영어로 받음
  });

  testWidgets('언어: 맨 위 이름 줄의 버튼으로 바꾸면 문구가 바뀌고 술을 새 언어로 다시 받는다', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await passAgeGate(tester);
    expect(inNavBar(ko.mapNav), findsOneWidget);

    await chooseLang(tester, AppLang.en);
    expect(inNavBar(en.mapNav), findsOneWidget);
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
    await tester.tap(find.text(en.recommendByFood));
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
    expect(
      find.text(Strings.langName(AppLang.ko)),
      findsNothing,
    ); // 이름 줄이 넘치지 않게 글은 숨김

    await tester.tap(find.byTooltip(Strings.langLabel));
    await tester.pumpAndSettle();
    final items = tester.widgetList<CheckedPopupMenuItem<AppLang>>(
      find.byType(CheckedPopupMenuItem<AppLang>),
    );
    expect(
      {for (final i in items) i.value: i.checked},
      {AppLang.ko: true, AppLang.en: false},
    );
  });

  group('회사 소개: 탭마다 붙이지 않고 맨 위 ⓘ 로 여는 창, 음주 경고는 나이 확인 화면', () {
    testWidgets('나이 확인 화면에 음주 경고가 있다', (tester) async {
      await pumpApp(tester, FakeApi());
      expect(find.text(ko.drinkWarning), findsOneWidget);
    });

    testWidgets('탭 화면에는 회사 소개 · 경고가 없다(가볍게)', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      for (final nav in [ko.mapNav, ko.pairingNav, ko.visitTitle]) {
        await tester.tap(find.text(nav).last);
        await tester.pumpAndSettle();
        expect(find.text(ko.footerCompany), findsNothing);
        expect(find.text(ko.drinkWarning), findsNothing);
      }
    });

    testWidgets('지도 탭 맨 아래 자료 출처는 이름표 + 내용 표', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      // 끌기는 가운데 지도가 받아 버리므로 목록을 맨 끝으로 바로 옮깁니다.
      final position = tester.state<ScrollableState>(page).position;
      for (var i = 0; i < 10; i++) {
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        if (position.pixels == position.maxScrollExtent) break;
      }
      expect(find.text(ko.sourceTitle), findsOneWidget);
      // 이름표와 내용이 같은 줄(위쪽이 같음)에 나란히
      for (final (label, value) in [
        (ko.sourceMapLabel, ko.sourceMap),
        (ko.sourcePhotoLabel, ko.sourcePhoto),
      ]) {
        final l = find.descendant(of: page, matching: find.text(label));
        expect(tester.getTopLeft(l).dy, tester.getTopLeft(find.text(value)).dy);
        expect(
          tester.getTopLeft(l).dx,
          lessThan(tester.getTopLeft(find.text(value)).dx),
        );
      }
      expect(find.text(ko.sourceVersionLabel), findsOneWidget);
      expect(find.text(ko.sourceLicenseLabel), findsOneWidget);
    });

    Future<void> expectAboutSheet(WidgetTester tester, Strings s) async {
      await tester.tap(find.byTooltip(s.aboutOpen));
      await tester.pumpAndSettle();
      final lines = [
        s.footerCompany,
        s.footerAbout,
        s.footerTrade,
        '${s.footerCeo} · ${s.footerPlace}',
        s.drinkWarning,
        s.footerCopyright,
      ];
      for (final text in lines) {
        expect(find.text(text), findsOneWidget);
      }
      // 자료 출처는 지도 탭 맨 아래 표에만: 창 안에는 겹쳐 적지 않는다
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining('OpenStreetMap'),
        ),
        findsNothing,
      );
      // 차례: 회사 정보 → 경고 → ©
      for (var i = 1; i < lines.length; i++) {
        expect(
          tester.getTopLeft(find.text(lines[i])).dy,
          greaterThan(tester.getTopLeft(find.text(lines[i - 1])).dy),
        );
      }
      // 아래로 밀거나 바깥을 누르면 닫힌다
      await tester.tapAt(const Offset(195, 20));
      await tester.pumpAndSettle();
      expect(find.text(s.footerCompany), findsNothing);
    }

    testWidgets('ⓘ 를 누르면 회사 소개 창(지도 · 경험하기 탭 어디서든)', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      await expectAboutSheet(tester, ko);
      await tester.tap(find.text(ko.visitTitle).last);
      await tester.pumpAndSettle();
      await expectAboutSheet(tester, ko);
    });

    testWidgets('영어로 바꾸면 창도 영어', (tester) async {
      await pumpApp(tester, FakeApi());
      await passAgeGate(tester);
      await chooseLang(tester, AppLang.en);
      await expectAboutSheet(tester, en);
      expect(find.text(ko.drinkWarning), findsNothing);
    });
  });
}
