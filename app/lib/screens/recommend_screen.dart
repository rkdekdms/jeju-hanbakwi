import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/pairing_controller.dart';
import '../controllers/roulette_controller.dart';
import '../controllers/taste_controller.dart';
import '../theme.dart';
import '../widgets/method_tiles.dart';
import '../widgets/state_views.dart';
import 'recommend/cocktail_section.dart';
import 'recommend/gift_section.dart';
import 'recommend/pairing_section.dart';
import 'recommend/roulette_section.dart';
import 'recommend/taste_section.dart';

/// 추천 탭(웹 /pairing): 위 칩으로 방법(음식으로 · 취향으로 · 선물 고르기 · 홈 칵테일)을 고르면 그 하나만 보입니다. 둘 다 3가지씩.
/// 맨 아래는 제주 술로 만드는 홈 칵테일(앱 안 임시 데이터라 서버를 부르지 않음).
/// 화면 조립만 하고, 상태와 서버 묻기는 각 컨트롤러가 맡습니다.
class RecommendScreen extends StatefulWidget {
  const RecommendScreen({super.key});

  @override
  State<RecommendScreen> createState() => _RecommendScreenState();
}

class _RecommendScreenState extends State<RecommendScreen> {
  PairingController? _pairing;
  TasteController? _taste;
  PairingController? _gift; // 선물 고르기(같은 상태 흐름, 다른 주소)
  RouletteController? _roulette; // 아무거나(룰렛)
  String _method =
      'food'; // food · taste · gift · cocktail · roulette (고른 방법 하나만 보여 줍니다)

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _pairing ??= PairingController(scope.api, scope.language, scope.aiKey);
    _taste ??= TasteController(scope.api, scope.language);
    _gift ??= PairingController.gift(scope.api, scope.language, scope.aiKey);
    _roulette ??= RouletteController(scope.api, scope.language);
  }

  @override
  void dispose() {
    _pairing?.dispose();
    _taste?.dispose();
    _gift?.dispose();
    _roulette?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
      children: [
        CenteredBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 룰렛은 타일이 아니라 제목 줄 오른쪽 알약 버튼입니다(타일이 5개가 되면 하나가 밑으로 떨어져 보기 싫어서).
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SectionHead(
                      title: s.recommendTitle,
                      lead: s.recommendLead,
                      big: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _RoulettePill(
                    label: s.recommendByRoulette,
                    selected: _method == 'roulette',
                    onTap: () => setState(() => _method = 'roulette'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              MethodTiles(
                selected: _method,
                onSelect: (key) => setState(() => _method = key),
                tiles: [
                  MethodTile(
                    key: 'food',
                    icon: Icons.restaurant,
                    label: s.recommendByFood,
                    hint: s.recommendHintFood,
                  ),
                  MethodTile(
                    key: 'taste',
                    icon: Icons.favorite_border,
                    label: s.recommendByTaste,
                    hint: s.recommendHintTaste,
                  ),
                  MethodTile(
                    key: 'gift',
                    icon: Icons.card_giftcard,
                    label: s.recommendByGift,
                    hint: s.recommendHintGift,
                  ),
                  MethodTile(
                    key: 'cocktail',
                    icon: Icons.local_bar,
                    label: s.recommendByCocktail,
                    hint: s.recommendHintCocktail,
                  ),
                ],
              ),
              const SizedBox(height: 40),
              switch (_method) {
                'taste' => TasteSection(controller: _taste!),
                'gift' => GiftSection(controller: _gift!),
                'cocktail' => const CocktailSection(),
                'roulette' => RouletteSection(controller: _roulette!),
                _ => PairingSection(controller: _pairing!),
              },
            ],
          ),
        ),
      ],
    );
  }
}

/// 제목 줄 오른쪽의 "아무거나" 알약 버튼. 고르면 감귤빛으로 채워집니다.
class _RoulettePill extends StatelessWidget {
  const _RoulettePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.amber : Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: AppColors.amber)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.casino_outlined,
                  size: 20,
                  color: selected ? AppColors.night : AppColors.amber,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.night : AppColors.amber,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
