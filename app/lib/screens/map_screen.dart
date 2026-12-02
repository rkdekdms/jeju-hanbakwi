import 'package:flutter/material.dart';

import '../app_scope.dart';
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
    final scope = AppScope.of(context);
    _controller ??= SoolsController(scope.api, scope.favorites, scope.language)..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller!;
    final s = context.strings;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
        children: [
          CenteredBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHead(eyebrow: s.eyebrow, title: s.title, lead: s.lead, big: true),
                const SizedBox(height: 24),
                switch (c.status) {
                  LoadStatus.ready => _Explorer(c),
                  LoadStatus.error => ErrorBox(message: s.errorMessage(c.error ?? ''), onRetry: c.load),
                  _ => LoadingBox(message: s.soolLoading),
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
    final s = context.strings;
    final data = c.data!;
    final shown = c.shown;
    final selected = c.selected;
    // 갈래 · 양조장이 바뀌면 목록을 처음 개수부터, 지도를 새 범위로 다시 그리게 하는 열쇠
    final groupKey = c.onlyFavorites ? 'favorites' : (c.group ?? 'all');
    final viewKey = '$groupKey-${selected?.key ?? 'all'}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.heroCount(c.allPins.length, c.all.length),
          style: const TextStyle(fontSize: 18, color: AppColors.amber, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            NightChip(
              label: s.allChip(c.all.length),
              selected: c.group == null && !c.onlyFavorites,
              onTap: () => c.chooseGroup(null),
            ),
            // 거르기는 한국어 갈래 값(g)으로 하고, 칩에는 지금 언어의 이름만 보여 줍니다.
            for (final g in soolGroups)
              NightChip(
                label: '${s.groupName(g)} ${c.countOf(g)}',
                selected: c.group == g,
                onTap: () => c.chooseGroup(g),
              ),
            NightChip(label: s.favoriteChip(c.favoriteCount), selected: c.onlyFavorites, onTap: c.chooseFavorites),
          ],
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.soft),
          child: Container(
            height: 360,
            decoration: BoxDecoration(border: Border.all(color: AppColors.nightLine)),
            child: BreweryMap(
              key: ValueKey('map-$groupKey'),
              pins: c.pins,
              selectedKey: selected?.key,
              onSelect: c.select,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(s.mapNote, style: AppText.small),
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
                        s.mapSelected(selected.name),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(selected.address, style: AppText.small),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                NightChip(label: s.mapAll, selected: false, onTap: () => c.select(null)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        if (c.onlyFavorites) ...[Text(s.favoriteNote, style: AppText.small), const SizedBox(height: 12)],
        if (shown.isEmpty)
          NoticeBox(message: c.onlyFavorites ? s.favoriteEmpty : s.soolEmpty)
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
        ),
      ],
    );
  }
}

/// 화면 아래 "자료 출처" 표: 이름표(왼쪽) + 내용(오른쪽). 한 줄로 이어 쓰면 어디까지가 무엇인지 알아보기 어려워 나눴습니다.
class _SourceNote extends StatelessWidget {
  const _SourceNote({required this.name, required this.url, required this.version, required this.license});
  final String name;
  final String url;
  final String version;
  final String license;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    // 데이터 이름 · 이용 조건은 서버가 원문(한국어) 그대로 줍니다. 출처 표기는 원문을 바꾸지 않는 것이 맞아 그대로 둡니다.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.sourceTitle,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ivoryMuted),
        ),
        const SizedBox(height: 12),
        _SourceRow(s.sourceDataLabel, LinkText(s.sourceLink(name), url: url, fontSize: 13)),
        _SourceRow(s.sourceVersionLabel, Text(version, style: AppText.small)),
        _SourceRow(s.sourceLicenseLabel, Text(license, style: AppText.small)),
        _SourceRow(s.sourceMapLabel, Text(s.sourceMap, style: AppText.small)),
        _SourceRow(s.sourcePhotoLabel, Text(s.sourcePhoto, style: AppText.small)),
      ],
    );
  }
}

/// 출처 표 한 줄: 왼쪽 이름표(고정 폭) + 오른쪽 내용.
class _SourceRow extends StatelessWidget {
  const _SourceRow(this.label, this.value);
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 88, child: Text(label, style: AppText.small)),
          const SizedBox(width: 12),
          Expanded(child: value),
        ],
      ),
    );
  }
}
