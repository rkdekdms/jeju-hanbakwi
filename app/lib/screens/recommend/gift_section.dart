import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../brand.dart';
import '../../controllers/load_status.dart';
import '../../controllers/pairing_controller.dart';
import '../../gift.dart';
import '../../theme.dart';
import '../../widgets/ai_quota_note.dart';
import '../../widgets/night_chip.dart';
import '../../widgets/state_views.dart';
import 'pick_cards.dart';

/// 선물 고르기: 누구에게 · 예산 · 취향 → 서버(GET /sools/gift) 추천 → 이유와 함께 술 카드.
/// 상태 흐름은 음식 찾기와 같은 [PairingController](gift 생성자)가 맡고, 세 칸을 한 줄로 합치는 일은 gift.dart 가 합니다.
class GiftSection extends StatefulWidget {
  const GiftSection({super.key, required this.controller});
  final PairingController controller;

  @override
  State<GiftSection> createState() => _GiftSectionState();
}

class _GiftSectionState extends State<GiftSection> {
  final _who = TextEditingController();
  final _budget = TextEditingController();
  final _taste = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 받는 사람이 비었는지에 따라 버튼을 켜고 끕니다
    _who.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _who.dispose();
    _budget.dispose();
    _taste.dispose();
    super.dispose();
  }

  String get _wish => composeWish(_who.text, _budget.text, _taste.text);

  void _search() {
    FocusScope.of(context).unfocus();
    widget.controller.search(_wish);
  }

  void _pick(GiftExample example) {
    _who.text = example.who;
    _budget.text = example.budget;
    _taste.text = example.taste;
    _search();
  }

  Widget _field(TextEditingController c, String hint, int max) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      controller: c,
      maxLength: max,
      decoration: InputDecoration(hintText: hint, counterText: ''),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = context.strings;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final canSearch = _wish.isNotEmpty && c.status != LoadStatus.loading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 방법 타일이 이름을 보여 주므로 큰 제목 없이 한 줄 설명만 보여 줍니다.
            Text(
              s.giftLead,
              style: AppText.lead.copyWith(
                fontSize: 16,
                color: AppColors.ivory,
              ),
            ),
            const SizedBox(height: 20),
            _field(_who, s.giftWho, 30),
            _field(_budget, s.giftBudget, 20),
            _field(_taste, s.giftTaste, 30),
            const SizedBox(height: 4),
            // 휴대폰에서 놓치지 않게 입력칸과 같은 너비로 꽉 채웁니다.
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: canSearch ? _search : null,
                child: Text(s.giftButton),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in s.giftExamples)
                  NightChip(
                    label: e.label,
                    selected: false,
                    onTap: () => _pick(e),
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
        return NoticeBox(message: s.giftIdle);
      case LoadStatus.loading:
        return LoadingBox(message: s.giftLoading);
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
              NoticeBox(message: s.giftEmpty),
              note,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.giftResult(data.total),
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.amber,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              data.mode == 'ai' ? s.giftNoteAi : s.giftNote,
              style: AppText.small,
            ),
            const SizedBox(height: 20),
            PickCards(
              picks: [
                for (final p in data.items) (sool: p.sool, note: s.giftPick(p)),
              ],
            ),
            note,
          ],
        );
    }
  }
}
