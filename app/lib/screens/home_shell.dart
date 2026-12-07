import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import '../widgets/about_sheet.dart';
import '../widgets/brand_logo.dart';
import '../widgets/language_switch.dart';
import 'chat_screen.dart';
import 'map_screen.dart';
import 'recommend_screen.dart';
import 'visit_screen.dart';

/// 탭 3개(웹의 위 메뉴: 지도 · 추천 · 경험하기)를 담는 틀. 맨 위에는 학습용 표시 줄과 서비스 이름 · 언어 버튼.
/// 좁은 화면은 하단 탭, 넓은 화면(크롬 · 태블릿)은 왼쪽 메뉴.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void _go(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    // 탭 이름은 언어에 따라 바뀌므로 그릴 때마다 만듭니다.
    final tabs = [
      (icon: Icons.map_outlined, selected: Icons.map, label: s.mapNav),
      (icon: Icons.restaurant_outlined, selected: Icons.restaurant, label: s.pairingNav),
      (icon: Icons.local_activity_outlined, selected: Icons.local_activity, label: s.visitTitle),
    ];
    // IndexedStack: 탭을 바꿔도 각 화면이 상태(고른 갈래, 찾은 결과)를 그대로 가집니다.
    final pages = IndexedStack(index: _tab, children: const [MapScreen(), RecommendScreen(), VisitScreen()]);
    // 이름 줄(이름 + 언어 버튼)은 좁은 화면 · 넓은 화면 모두 웹의 머리글처럼 맨 위에 둡니다.
    // (왼쪽 메뉴는 폭이 좁아 언어 버튼이 들어가지 않아서, 메뉴 위에 이름을 따로 두지 않습니다)
    final wide = MediaQuery.sizeOf(context).width >= 768;
    // 술 안내 챗봇: 어느 탭에서나 오른쪽 아래 로고 단추로 엽니다(웹과 같음).
    final chatButton = FloatingActionButton.extended(
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ChatScreen())),
      tooltip: s.chatOpen,
      backgroundColor: AppColors.nightCard,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.amber)),
      // 글 대신 로고. 화면 읽기 프로그램에는 "술 상담"으로 읽힙니다(로고 자체의 이름은 감춤).
      label: Semantics(
        label: s.chatOpen,
        button: true,
        child: const ExcludeSemantics(child: BrandLogo(height: 36)),
      ),
    );
    final body = SafeArea(
      bottom: false,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.nightRaised,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              s.learningNotice,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.ivoryMuted),
            ),
          ),
          const _BrandBar(),
          Expanded(child: pages),
        ],
      ),
    );

    if (wide) {
      return Scaffold(
        floatingActionButton: chatButton,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _tab,
              onDestinationSelected: _go,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final t in tabs)
                  NavigationRailDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: Text(t.label)),
              ],
            ),
            const VerticalDivider(width: 1, color: AppColors.nightLine),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      floatingActionButton: chatButton,
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _go,
        destinations: [
          for (final t in tabs)
            NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: t.label),
        ],
      ),
    );
  }
}

/// 웹 머리글의 서비스 이름(탐라아라길) + 오른쪽에 ⓘ(회사 소개) · 언어 버튼. 어느 탭에서든 이름이 보이고 언어를 바꿀 수 있습니다.
class _BrandBar extends StatelessWidget {
  const _BrandBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.nightLine)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Align(alignment: Alignment.centerLeft, child: BrandLogo(height: 44)),
          ),
          const AboutButton(),
          const SizedBox(width: 4),
          const LanguageSwitch(),
        ],
      ),
    );
  }
}
