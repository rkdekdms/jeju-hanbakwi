import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/pairing_controller.dart';
import '../controllers/taste_controller.dart';
import '../widgets/site_footer.dart';
import '../widgets/state_views.dart';
import 'recommend/pairing_section.dart';
import 'recommend/taste_section.dart';

/// 추천 탭(웹 /pairing): 위는 음식에 맞는 제주 술, 아래는 나에게 맞는 제주 술(취향). 둘 다 3가지씩.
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
    _pairing ??= PairingController(scope.api, scope.language);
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
      // 바닥글 띠가 화면 끝까지 닿도록 좌우 여백은 본문에만 줍니다.
      padding: const EdgeInsets.only(top: 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CenteredBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHead(title: s.recommendTitle, lead: s.recommendLead, big: true),
                const SizedBox(height: 40),
                PairingSection(controller: _pairing!),
                const SizedBox(height: 56),
                TasteSection(controller: _taste!),
              ],
            ),
          ),
        ),
        const SizedBox(height: 48),
        const SiteFooter(),
      ],
    );
  }
}
