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
              SectionHead(
                title: s.recommendTitle,
                lead: s.recommendLead,
                big: true,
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
              const SizedBox(height: 8),
              // 룰렛은 타일 밑에 한 줄 가득 큰 배너로 둡니다(타일 2×2 는 그대로, 눈에 잘 띄게).
              _RouletteBanner(
                title: s.recommendByRoulette,
                hint: s.recommendHintRoulette,
                selected: _method == 'roulette',
                onTap: () => setState(() => _method = 'roulette'),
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

/// 타일 밑 "아무거나 골라줘" 배너. 고르면 감귤빛으로 채워집니다.
class _RouletteBanner extends StatelessWidget {
  const _RouletteBanner({
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.soft);
    final main = selected ? AppColors.night : AppColors.amber;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? AppColors.amber
            : AppColors.amber.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected
                ? AppColors.amber
                : AppColors.amber.withValues(alpha: 0.6),
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.casino_outlined, size: 32, color: main),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: main,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: TextStyle(
                          fontSize: 13,
                          color: selected
                              ? AppColors.night.withValues(alpha: 0.8)
                              : AppColors.ivoryMuted,
                        ),
                      ),
                    ],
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
