import 'package:flutter/material.dart';

import '../brand.dart';
import '../theme.dart';
import 'map_screen.dart';
import 'recommend_screen.dart';
import 'visit_screen.dart';

/// 탭 3개(웹의 위 메뉴: 지도 · 추천 · 경험하기)를 담는 틀. 맨 위에는 학습용 표시 줄과 서비스 이름.
/// 좁은 화면은 하단 탭, 넓은 화면(크롬 · 태블릿)은 왼쪽 메뉴.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _tabs = [
    (icon: Icons.map_outlined, selected: Icons.map, label: Brand.mapNav),
    (icon: Icons.restaurant_outlined, selected: Icons.restaurant, label: Brand.pairingNav),
    (icon: Icons.local_activity_outlined, selected: Icons.local_activity, label: Brand.visitTitle),
  ];

  void _go(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    // IndexedStack: 탭을 바꿔도 각 화면이 상태(고른 갈래, 찾은 결과)를 그대로 가집니다.
    final pages = IndexedStack(index: _tab, children: const [MapScreen(), RecommendScreen(), VisitScreen()]);
    // 넓은 화면은 왼쪽 메뉴 위에 이름이 있으므로, 좁은 화면에만 웹의 머리글처럼 이름 줄을 둡니다.
    final wide = MediaQuery.sizeOf(context).width >= 768;
    final body = SafeArea(
      bottom: false,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.nightRaised,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Text(
              Brand.learningNotice,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.ivoryMuted),
            ),
          ),
          if (!wide) const _BrandBar(),
          Expanded(child: pages),
        ],
      ),
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _tab,
              onDestinationSelected: _go,
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(Brand.name, style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 2)),
              ),
              destinations: [
                for (final t in _tabs)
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
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _go,
        destinations: [
          for (final t in _tabs)
            NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: t.label),
        ],
      ),
    );
  }
}

/// 웹 머리글의 서비스 이름(탐라아라길). 앱에서도 어느 탭에서든 이름이 보이게 합니다.
class _BrandBar extends StatelessWidget {
  const _BrandBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.nightLine))),
      child: Semantics(
        header: true,
        child: const Text(
          Brand.name,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 3, color: AppColors.ivory),
        ),
      ),
    );
  }
}
