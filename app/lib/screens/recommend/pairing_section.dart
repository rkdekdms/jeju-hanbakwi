import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../brand.dart';
import '../../controllers/load_status.dart';
import '../../controllers/pairing_controller.dart';
import '../../sool_utils.dart';
import '../../theme.dart';
import '../../widgets/night_chip.dart';
import '../../widgets/state_views.dart';
import 'pick_cards.dart';

/// 음식에 맞는 제주 술: 음식 이름 입력(또는 예시 칩) → 서버 추천 → 이유와 함께 술 카드.
/// 고르는 일은 서버(AI 추천 + 규칙)가 하고, 화면은 받은 순서 그대로 보여 줍니다.
class PairingSection extends StatefulWidget {
  const PairingSection({super.key, required this.controller});
  final PairingController controller;

  @override
  State<PairingSection> createState() => _PairingSectionState();
}

class _PairingSectionState extends State<PairingSection> {
  final _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {})); // 글이 비었는지에 따라 찾기 버튼을 켜고 끕니다
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    widget.controller.search(_input.text);
  }

  void _pick(String food) {
    _input.text = food;
    _search();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final canSearch = normalizeFood(_input.text).isNotEmpty && c.status != LoadStatus.loading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHead(title: Brand.pairingTitle, lead: Brand.pairingLead),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.search,
                    inputFormatters: [LengthLimitingTextInputFormatter(maxFoodLength)],
                    onSubmitted: (_) => _search(),
                    decoration: const InputDecoration(hintText: Brand.pairingPlaceholder),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: canSearch ? _search : null, child: const Text(Brand.pairingButton)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final food in Brand.pairingExamples)
                  NightChip(label: food, selected: false, onTap: () => _pick(food)),
              ],
            ),
            const SizedBox(height: 24),
            _result(c),
          ],
        );
      },
    );
  }

  Widget _result(PairingController c) {
    switch (c.status) {
      case LoadStatus.idle:
        return const NoticeBox(message: Brand.pairingIdle);
      case LoadStatus.loading:
        return const LoadingBox(message: Brand.pairingLoading);
      case LoadStatus.error:
        return ErrorBox(message: c.error ?? '', onRetry: c.retry);
      case LoadStatus.ready:
        final data = c.data!;
        if (data.total == 0 || data.items.isEmpty) return NoticeBox(message: Brand.pairingEmpty(data.food));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Brand.pairingResult(data.food, data.total),
              style: const TextStyle(fontSize: 18, color: AppColors.amber, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(data.mode == 'ai' ? Brand.pairingNoteAi : Brand.pairingNote, style: AppText.small),
            const SizedBox(height: 20),
            PickCards(picks: [for (final p in data.items) (sool: p.sool, note: pickNote(p))]),
          ],
        );
    }
  }
}
