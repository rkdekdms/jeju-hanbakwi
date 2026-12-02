import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'links.dart';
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
    final placeholder = PhotoPlaceholder(groupOf(sool.kind) ?? sool.kind, fontSize: compact ? 14 : 22);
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
              semanticLabel: '${sool.name} 상품 사진',
              fallback: placeholder,
            ),
          ),
          if (showCredit && sool.imageSourceUrl != null) PhotoBadge(Brand.productPhotoCredit, url: sool.imageSourceUrl),
        ],
      ),
    );
  }
}

/// 공공데이터 술 카드 한 장: 사진 → (추천 이유) → 주종 · 도수 → 이름 → 양조장 → 소개(세 줄) → 자세히(펼치기).
/// [note] 는 추천 화면에서 "왜 이 술인지"(서버가 준 이유)를 보여 줄 때 씁니다.
class SoolCard extends StatefulWidget {
  const SoolCard({super.key, required this.sool, this.note});
  final Sool sool;
  final String? note;

  @override
  State<SoolCard> createState() => _SoolCardState();
}

class _SoolCardState extends State<SoolCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final sool = widget.sool;
    final spec = formatSpec(sool.abv, sool.volumeMl);
    final city = cityOf(sool.address);
    final summary = sool.intro.isNotEmpty ? sool.intro : (sool.feature.isNotEmpty ? sool.feature : Brand.soolNoIntro);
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
                Positioned(top: 8, right: 8, child: FavoriteButton(soolId: sool.id, soolName: sool.name)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.note != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.amber),
                      borderRadius: BorderRadius.circular(AppRadius.soft),
                    ),
                    child: Text(
                      widget.note!,
                      style: const TextStyle(fontSize: 12, color: AppColors.amber, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: sool.kind),
                      if (spec.isNotEmpty)
                        TextSpan(
                          text: ' · $spec',
                          style: const TextStyle(color: AppColors.ash),
                        ),
                    ],
                  ),
                  style: const TextStyle(fontSize: 13, letterSpacing: 1.5, color: AppColors.amber),
                ),
                const SizedBox(height: 8),
                Text(sool.name, style: AppText.section),
                const SizedBox(height: 6),
                Text(
                  city.isEmpty ? sool.brewery : '${sool.brewery} · $city',
                  style: const TextStyle(fontSize: 13, color: AppColors.ivoryMuted),
                ),
                // 펼치면 아래 "소개"에 같은 글이 전부 나오므로, 세 줄 요약은 접혀 있을 때만 보여 줍니다.
                if (!_open) ...[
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
                  Text(
                    '${Brand.soolAwards} ${sool.awards.length}건',
                    style: const TextStyle(fontSize: 13, color: AppColors.amber),
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1),
                InkWell(
                  onTap: () => setState(() => _open = !_open),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        const Text(Brand.soolMore, style: TextStyle(fontSize: 14)),
                        const Spacer(),
                        Icon(_open ? Icons.expand_less : Icons.expand_more, color: AppColors.ash),
                      ],
                    ),
                  ),
                ),
                if (_open) _Details(sool: sool),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.sool});
  final Sool sool;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sool.intro.isNotEmpty) _Row('소개', sool.intro),
        if (sool.feature.isNotEmpty) _Row('특징 · 어울리는 음식', sool.feature),
        _Row('양조장 주소', sool.address),
        if (sool.awards.isNotEmpty) _Row('수상', sool.awards.join(' / ')),
        if (sool.homepage.isNotEmpty) ...[
          const Text('홈페이지', style: TextStyle(fontSize: 13, color: AppColors.ash)),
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
