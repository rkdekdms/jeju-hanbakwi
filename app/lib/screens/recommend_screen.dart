import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/pairing_controller.dart';
import '../controllers/taste_controller.dart';
import '../widgets/state_views.dart';
import 'recommend/cocktail_section.dart';
import 'recommend/pairing_section.dart';
import 'recommend/taste_section.dart';

/// 추천 탭(웹 /pairing): 위는 음식에 맞는 제주 술, 가운데는 나에게 맞는 제주 술(취향). 둘 다 3가지씩.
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _pairing ??= PairingController(scope.api, scope.language, scope.aiKey);
    _taste ??= TasteController(scope.api, scope.language);
  }

  @override
  void dispose() {
    _pairing?.dispose();
    _taste?.dispose();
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
              SectionHead(title: s.recommendTitle, lead: s.recommendLead, big: true),
              const SizedBox(height: 40),
              PairingSection(controller: _pairing!),
              const SizedBox(height: 56),
              TasteSection(controller: _taste!),
              const SizedBox(height: 56),
              const CocktailSection(),
            ],
          ),
        ),
      ],
    );
  }
}
