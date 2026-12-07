import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_scope.dart';
import '../../brand.dart';
import '../../controllers/load_status.dart';
import '../../controllers/pairing_controller.dart';
import '../../sool_utils.dart';
import '../../theme.dart';
import '../../widgets/ai_quota_note.dart';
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

  /// 예시 칩: 입력칸에는 지금 언어의 이름을 보여 주고, 서버에는 한국어 음식 이름을 보냅니다
  /// (서버는 한국어 소개 글에서 음식을 찾기 때문).
  void _pick(FoodExample food) {
    _input.text = food.label;
    FocusScope.of(context).unfocus();
    widget.controller.search(food.value);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = context.strings;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final canSearch =
            normalizeFood(_input.text).isNotEmpty &&
            c.status != LoadStatus.loading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 방법 타일이 이름을 보여 주므로 큰 제목 없이 한 줄 설명만 보여 줍니다.
            Text(
              s.pairingLead,
              style: AppText.lead.copyWith(
                fontSize: 16,
                color: AppColors.ivory,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.search,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(maxFoodLength),
                    ],
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(hintText: s.pairingPlaceholder),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: canSearch ? _search : null,
                  child: Text(s.pairingButton),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final food in s.pairingExamples)
                  NightChip(
                    label: food.label,
                    selected: false,
                    onTap: () => _pick(food),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            _result(c, s),
          ],
        );
      },
    );
  }

  Widget _result(PairingController c, Strings s) {
    switch (c.status) {
      case LoadStatus.idle:
        return NoticeBox(message: s.pairingIdle);
      case LoadStatus.loading:
        return LoadingBox(message: s.pairingLoading);
      case LoadStatus.error:
        return ErrorBox(
          message: s.errorMessage(c.error ?? ''),
          onRetry: c.retry,
        );
      case LoadStatus.ready:
        final data = c.data!;
        // AI 를 몇 번 더 쓸 수 있는지 · 내 키 칸. 결과가 없어도 보여 줍니다(키가 틀렸다는 안내 등).
        final quota = data.quota;
        final note = quota == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 24),
                child: AiQuotaNote(quota: quota, onRetry: c.retry),
              );
        if (data.total == 0 || data.items.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NoticeBox(message: s.pairingEmpty(data.food)),
              note,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.pairingResult(data.food, data.total),
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.amber,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              data.mode == 'ai' ? s.pairingNoteAi : s.pairingNote,
              style: AppText.small,
            ),
            const SizedBox(height: 20),
            PickCards(
              picks: [
                for (final p in data.items)
                  (sool: p.sool, note: s.pairingPick(p)),
              ],
            ),
            note,
          ],
        );
    }
  }
}
