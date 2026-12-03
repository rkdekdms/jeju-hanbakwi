import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'my_rating.dart';
import 'links.dart';
import 'night_chip.dart';
import 'web_photo.dart';

/// 술 사진 칸. 상품 사진(누끼) → 없거나 못 불러오면 갈래 이름(글자 칸).
/// 상품 사진은 저작권 때문에 git 에 없고 웹에만 있습니다(docs/api.md 의 image_url).
/// 예전에는 대신 갈래 사진(위키미디어)을 썼지만, 출처 표기를 화면에서 뺐기 때문에 글자 칸만 씁니다.
class SoolPhoto extends StatelessWidget {
  const SoolPhoto({super.key, required this.sool, this.showCredit = true, this.compact = false});
  final Sool sool;
  final bool showCredit; // 출처 꼬리표를 붙일지(작은 진열장 카드에서는 뺌)
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final placeholder = PhotoPlaceholder(s.groupName(groupOf(sool.kind) ?? sool.kind), fontSize: compact ? 14 : 22);
    if (sool.imageUrl == null) return placeholder;
    return BottleStage(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: compact ? const EdgeInsets.fromLTRB(8, 12, 8, 12) : const EdgeInsets.fromLTRB(16, 20, 16, 40),
            child: WebPhoto(
              path: sool.imageUrl,
              fit: BoxFit.contain,
              semanticLabel: s.productPhotoLabel(sool.name),
              fallback: placeholder,
            ),
          ),
          if (showCredit && sool.imageSourceUrl != null) PhotoBadge(s.productPhotoCredit, url: sool.imageSourceUrl),
        ],
      ),
    );
  }
}

/// 공공데이터 술 카드 한 장: 사진 → (추천 이유) → 주종 · 도수 → 이름 → 양조장 → 소개(세 줄) → 자세히 보기.
/// "자세히 보기"는 카드 안에서 펼치지 않고 화면 가운데 창([showSoolSheet])으로 띄웁니다(사용자 요청: 새 창 느낌, 웹과 같음).
/// [note] 는 추천 화면에서 "왜 이 술인지"(서버가 준 이유)를 보여 줄 때 씁니다.
class SoolCard extends StatelessWidget {
  const SoolCard({
    super.key,
    required this.sool,
    this.note,
    this.all = const [],
    this.detailed = false,
    this.onOpenOther,
  });
  final Sool sool;
  final String? note;

  /// 지도 탭의 술 전부. 창에서 "이 양조장의 다른 술"을 찾는 데 씁니다(추천 화면처럼 비어 있으면 그 칸을 그리지 않음).
  final List<Sool> all;

  /// 창 안에서 쓰는 모양(소개 · 특징 · 주소 · 수상 · 홈페이지 · 다른 술). 다른 술을 누르면 [onOpenOther] 를 부릅니다.
  final bool detailed;
  final ValueChanged<Sool>? onOpenOther;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final others = sameBreweryOthers(all, sool);
    final spec = formatSpec(sool.abv, sool.volumeMl);
    final city = s.cityName(cityOf(sool.address));
    final summary = sool.intro.isNotEmpty ? sool.intro : (sool.feature.isNotEmpty ? sool.feature : s.soolNoIntro);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 240,
            child: Stack(
              fit: StackFit.expand,
              children: [
                SoolPhoto(sool: sool),
                Positioned(
                  top: 8,
                  right: 8,
                  child: FavoriteButton(soolId: sool.id, soolName: sool.name),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.amber),
                      borderRadius: BorderRadius.circular(AppRadius.soft),
                    ),
                    child: Text(note!, style: const TextStyle(fontSize: 12, color: AppColors.amber, height: 1.5)),
                  ),
                  const SizedBox(height: 12),
                ],
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: s.kindName(sool.kind)),
                      if (spec.isNotEmpty)
                        TextSpan(
                          text: ' · $spec',
                          style: const TextStyle(color: AppColors.ash),
                        ),
                    ],
                  ),
                  style: AppText.eyebrow,
                ),
                const SizedBox(height: 8),
                Text(sool.name, style: AppText.section),
                const SizedBox(height: 6),
                Text(
                  city.isEmpty ? sool.brewery : '${sool.brewery} · $city',
                  style: const TextStyle(fontSize: 13, color: AppColors.ivoryMuted),
                ),
                MyRating(soolId: sool.id, soolName: sool.name),
                // 창 안에서는 아래 "소개"에 같은 글이 전부 나오므로, 세 줄 요약은 목록 카드에서만 보여 줍니다.
                if (!detailed) ...[
                  const SizedBox(height: 10),
                  Text(
                    summary,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.ivoryMuted, height: 1.6),
                  ),
                ],
                if (sool.awards.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(s.awardsCount(sool.awards.length), style: const TextStyle(fontSize: 13, color: AppColors.amber)),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1),
                if (!detailed)
                  InkWell(
                    onTap: () => showSoolSheet(context, sool, all: all),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Text(s.soolMore, style: const TextStyle(fontSize: 14)),
                          const Spacer(),
                          const Icon(Icons.open_in_full, size: 18, color: AppColors.ash),
                        ],
                      ),
                    ),
                  ),
                if (detailed) ...[const SizedBox(height: 16), _Details(sool: sool)],
                // 같은 양조장의 다른 술은 창 안에서만 보여 줍니다(사용자 요청: 목록 카드는 짧게).
                if (detailed && others.isNotEmpty && onOpenOther != null) ...[
                  Text(s.soolSameBrewery, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final other in others)
                        NightChip(label: other.name, selected: false, onTap: () => onOpenOther!(other)),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 화면 가운데 창에 자세한 술 카드 한 장. 바깥을 누르거나 "닫기"로 닫힙니다(웹 SoolDetailSheet).
/// [all] 을 주면 카드에 "이 양조장의 다른 술"이 나오고, 누르면 이 창을 닫고 그 술의 창을 엽니다.
Future<void> showSoolSheet(BuildContext context, Sool sool, {List<Sool> all = const []}) {
  return showDialog<void>(
    context: context,
    builder: (sheet) => Dialog(
      backgroundColor: AppColors.night,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        // 화면 높이의 88% 까지만 차고, 넘치면 창 안에서 굴려 봅니다. 넓은 화면에서는 너무 퍼지지 않게 560 폭.
        constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(sheet).height * 0.88),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: NightChip(
                  label: sheet.strings.sheetClose,
                  selected: false,
                  onTap: () => Navigator.of(sheet).pop(),
                ),
              ),
              const SizedBox(height: 12),
              SoolCard(
                sool: sool,
                all: all,
                detailed: true,
                onOpenOther: (other) {
                  Navigator.of(sheet).pop();
                  // 창을 연 화면(context)으로 새 창을 엽니다. 닫힌 창의 context 는 더 쓸 수 없어서입니다.
                  showSoolSheet(context, other, all: all);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({required this.sool});
  final Sool sool;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    // 주소는 서버가 언어와 상관없이 한국어 원문으로 줍니다(찾아갈 때 현지에서 그대로 쓰는 글이라 그대로 둠).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sool.intro.isNotEmpty) _Row(s.detailIntro, sool.intro),
        if (sool.feature.isNotEmpty) _Row(s.detailFeature, sool.feature),
        _Row(s.detailAddress, sool.address),
        if (sool.awards.isNotEmpty) _Row(s.soolAwards, sool.awards.join(' / ')),
        if (sool.homepage.isNotEmpty) ...[
          Text(s.detailHomepage, style: const TextStyle(fontSize: 13, color: AppColors.ash)),
          LinkText(sool.homepage, url: sool.homepage, fontSize: 13),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.ash)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13, color: AppColors.ivoryMuted, height: 1.6)),
        ],
      ),
    );
  }
}
