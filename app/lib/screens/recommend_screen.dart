import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/pairing_controller.dart';
import '../controllers/taste_controller.dart';
import '../widgets/night_chip.dart';
import '../widgets/state_views.dart';
import 'recommend/cocktail_section.dart';
import 'recommend/gift_section.dart';
import 'recommend/pairing_section.dart';
import 'recommend/taste_section.dart';

/// 추천 탭(웹 /pairing): 위 칩으로 방법(음식으로 · 취향으로 · 선물 고르기)을 고르면 그 하나만 보입니다. 둘 다 3가지씩.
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
  String _method = 'food'; // food · taste · gift (고른 방법 하나만 보여 줍니다)

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _pairing ??= PairingController(scope.api, scope.language, scope.aiKey);
    _taste ??= TasteController(scope.api, scope.language);
    _gift ??= PairingController.gift(scope.api, scope.language, scope.aiKey);
  }

  @override
  void dispose() {
    _pairing?.dispose();
    _taste?.dispose();
    _gift?.dispose();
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
              const SizedBox(height: 40),
              Wrap(
                spacing: 8,
                children: [
                  NightChip(
                    label: s.recommendByFood,
                    selected: _method == 'food',
                    onTap: () => setState(() => _method = 'food'),
                  ),
                  NightChip(
                    label: s.recommendByTaste,
                    selected: _method == 'taste',
                    onTap: () => setState(() => _method = 'taste'),
                  ),
                  NightChip(
                    label: s.recommendByGift,
                    selected: _method == 'gift',
                    onTap: () => setState(() => _method = 'gift'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              switch (_method) {
                'taste' => TasteSection(controller: _taste!),
                'gift' => GiftSection(controller: _gift!),
                _ => PairingSection(controller: _pairing!),
              },
              const SizedBox(height: 56),
              const CocktailSection(),
            ],
          ),
        ),
      ],
    );
  }
}
