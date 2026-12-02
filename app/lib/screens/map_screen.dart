import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/load_status.dart';
import '../controllers/sools_controller.dart';
import '../sool_utils.dart';
import '../theme.dart';
import '../widgets/brewery_map.dart';
import '../widgets/links.dart';
import '../widgets/night_chip.dart';
import '../widgets/sool_gallery.dart';
import '../widgets/state_views.dart';

/// 첫 탭(웹 /): 제목 → 숫자 · 갈래 칩 → 양조장 지도 → (고른 양조장 안내) → 술 목록 → 출처.
/// 데이터는 SoolsController(→ api_client 의 GET /sools)가 받고, 거르기는 sool_utils.dart 가 합니다.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  SoolsController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // AppScope 는 initState 에서 꺼낼 수 없어 여기서 한 번만 만듭니다.
    _controller ??= SoolsController(AppScope.of(context).api)..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller!;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
        children: [
          CenteredBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHead(eyebrow: Brand.eyebrow, title: Brand.title, lead: Brand.lead, big: true),
                const SizedBox(height: 24),
                switch (c.status) {
                  LoadStatus.ready => _Explorer(c),
                  LoadStatus.error => ErrorBox(message: c.error ?? '', onRetry: c.load),
                  _ => const LoadingBox(message: Brand.soolLoading),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Explorer extends StatelessWidget {
  const _Explorer(this.c);
  final SoolsController c;

  @override
  Widget build(BuildContext context) {
    final data = c.data!;
    final shown = c.shown;
    final selected = c.selected;
    // 갈래 · 양조장이 바뀌면 목록을 처음 개수부터, 지도를 새 범위로 다시 그리게 하는 열쇠
    final viewKey = '${c.group ?? 'all'}-${selected?.key ?? 'all'}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Brand.heroCount(c.allPins.length, c.all.length),
          style: const TextStyle(fontSize: 18, color: AppColors.amber, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            NightChip(label: '전체 ${c.all.length}', selected: c.group == null, onTap: () => c.chooseGroup(null)),
            for (final g in soolGroups)
              NightChip(label: '$g ${c.countOf(g)}', selected: c.group == g, onTap: () => c.chooseGroup(g)),
          ],
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.soft),
          child: Container(
            height: 360,
            decoration: BoxDecoration(border: Border.all(color: AppColors.nightLine)),
            child: BreweryMap(
              key: ValueKey('map-${c.group ?? 'all'}'),
              pins: c.pins,
              selectedKey: selected?.key,
              onSelect: c.select,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(Brand.mapNote, style: AppText.small),
        if (selected != null) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.amber),
              borderRadius: BorderRadius.circular(AppRadius.soft),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Brand.mapSelected(selected.name),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(selected.address, style: AppText.small),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                NightChip(label: Brand.mapAll, selected: false, onTap: () => c.select(null)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        if (shown.isEmpty)
          const NoticeBox(message: Brand.soolEmpty)
        else
          SoolGallery(key: ValueKey(viewKey), sools: shown),
        const SizedBox(height: 32),
        const Divider(height: 1),
        const SizedBox(height: 20),
        _SourceNote(
          name: data.source.name,
          url: data.source.url,
          version: data.source.version,
          license: data.source.license,
          picked: data.source.picked,
        ),
      ],
    );
  }
}

/// 화면 아래 출처: 공공데이터 · 지도 · 사진.
class _SourceNote extends StatelessWidget {
  const _SourceNote({
    required this.name,
    required this.url,
    required this.version,
    required this.license,
    required this.picked,
  });
  final String name;
  final String url;
  final String version;
  final String license;
  final String picked;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('데이터 출처', style: AppText.small),
        LinkText('공공데이터포털 「$name」', url: url, fontSize: 13),
        Text('($version) · $license', style: AppText.small),
        if (picked.isNotEmpty) ...[const SizedBox(height: 8), Text(picked, style: AppText.small)],
        const SizedBox(height: 8),
        const Text('지도 · © OpenStreetMap 기여자. 상품 사진 · 더술닷컴(각 카드의 출처 링크), 학습용으로만 씀.', style: AppText.small),
        const SizedBox(height: 8),
        const Text('상품 사진이 없을 때의 갈래 사진 · 위키미디어 공용:', style: AppText.small),
        Wrap(
          spacing: 12,
          children: [
            for (final g in soolGroups)
              LinkText(
                '$g(${groupPhotos[g]!.credit}, ${groupPhotos[g]!.license})',
                url: groupPhotos[g]!.page,
                fontSize: 12,
              ),
          ],
        ),
      ],
    );
  }
}
