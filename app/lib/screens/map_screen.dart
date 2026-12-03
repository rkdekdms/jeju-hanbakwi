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
    _controller ??= SoolsController(scope.api, scope.favorites, scope.language, scope.ratings)..load();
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
                _HeroHead(eyebrow: s.eyebrow, title: s.title, lead: s.lead),
                const SizedBox(height: 20),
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

/// 지도 탭 맨 위 머리글: 작은 머리글(감귤색 짧은 줄 + 글) → 큰 제목 → 설명.
/// 다른 탭의 SectionHead 보다 한 단계 크고 간격이 넓어, 첫 화면에서 무엇을 하는 곳인지 먼저 읽히게 합니다.
class _HeroHead extends StatelessWidget {
  const _HeroHead({required this.eyebrow, required this.title, required this.lead});
  final String eyebrow;
  final String title;
  final String lead;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // 짧은 줄은 꾸밈이라 화면 읽기에서 뺍니다.
            const ExcludeSemantics(
              child: SizedBox(width: 20, height: 2, child: ColoredBox(color: AppColors.amber)),
            ),
            const SizedBox(width: 8),
            Flexible(child: Text(keepWords(eyebrow), style: AppText.eyebrow)),
          ],
        ),
        const SizedBox(height: 12),
        Text(title, style: AppText.heroTitle),
        const SizedBox(height: 10),
        Text(keepWords(lead), style: AppText.heroLead),
      ],
    );
  }
}

/// 숫자 요약 칸 하나("양조장 16곳"). 숫자만 크게 감귤색으로 보여 줍니다.
/// 아래 갈래 칩(누르는 알약 모양)과 헷갈리지 않게 모서리가 덜 둥근 칸으로, 테두리 없이 바탕색만 둡니다.
class _StatTile extends StatelessWidget {
  const _StatTile(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    // 문구를 숫자와 낱말로 나눠 숫자에만 강조 글꼴을 씁니다. 문구 순서는 언어마다 달라 그대로 따릅니다.
    final spans = <TextSpan>[];
    text.splitMapJoin(
      RegExp(r'\d+'),
      onMatch: (m) {
        spans.add(TextSpan(text: m[0], style: AppText.statNumber));
        return '';
      },
      onNonMatch: (t) {
        if (t.isNotEmpty) spans.add(TextSpan(text: t, style: AppText.statWord));
        return '';
      },
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: AppColors.nightCard, borderRadius: BorderRadius.circular(AppRadius.soft)),
      child: Text.rich(TextSpan(children: spans)),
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
    final groupKey = c.onlyRated ? 'rated' : (c.onlyFavorites ? 'favorites' : (c.group ?? 'all'));
    // 검색어가 바뀌어도 지도를 새로 그려, 찾은 양조장들이 모두 보이게 범위를 다시 맞춥니다.
    final mapKey = '$groupKey-${c.query.trim()}';
    final viewKey = '$mapKey-${selected?.key ?? 'all'}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [_StatTile(s.heroBreweries(c.allPins.length)), _StatTile(s.heroSools(c.all.length))],
        ),
        const SizedBox(height: 20),
        // 검색창: 칩보다 먼저 둬서 "이름을 알면 바로 찾기"가 눈에 띄게 합니다.
        _SearchBox(onChanged: c.search),
        // 목록은 지도 아래라 바로 안 보여서, 몇 가지를 찾았는지 검색창 바로 아래에 알려 줍니다.
        if (c.query.trim().isNotEmpty && shown.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(s.searchFound(shown.length), style: const TextStyle(fontSize: 13, color: AppColors.amber)),
          ),
        ],
        const SizedBox(height: 16),
        // 칩은 한 줄로 두고 옆으로 밀어 봅니다(여러 줄로 들쭉날쭉 쌓이면 어수선해서).
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              NightChip(
                label: s.allChip(c.all.length),
                selected: c.group == null && !c.onlyFavorites && !c.onlyRated,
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
              NightChip(label: s.ratingChip(c.ratedSools.length), selected: c.onlyRated, onTap: c.chooseRated),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.soft),
          child: Container(
            height: 360,
            decoration: BoxDecoration(border: Border.all(color: AppColors.nightLine)),
            child: BreweryMap(
              key: ValueKey('map-$mapKey'),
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
                      // 버튼 글 앞의 여백만큼 왼쪽으로 당겨 주소 글과 줄을 맞춥니다. 좁은 화면에서는 전화 버튼이 아랫줄로 내려갑니다.
                      Transform.translate(
                        offset: const Offset(-8, 0),
                        child: Wrap(
                          children: [
                            CopyAddressButton(selected.address),
                            if (selected.phone.isNotEmpty) CallButton(selected.phone),
                          ],
                        ),
                      ),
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
        if (c.onlyRated) ...[Text(s.ratingNote, style: AppText.small), const SizedBox(height: 12)],
        if (shown.isEmpty)
          NoticeBox(
            message: c.query.trim().isNotEmpty
                ? s.searchEmpty(c.query.trim())
                : (c.onlyRated ? s.ratingEmpty : (c.onlyFavorites ? s.favoriteEmpty : s.soolEmpty)),
          )
        else
          SoolGallery(key: ValueKey(viewKey), sools: shown, all: c.all),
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

/// 술 이름 · 양조장 검색창. 글자를 칠 때마다 바로 거르고, 글이 있으면 오른쪽에 지우기(✕) 버튼이 나옵니다.
/// 입력 중인 글은 이 위젯이 들고 있고(TextEditingController), 거르기는 컨트롤러의 search 가 합니다.
class _SearchBox extends StatefulWidget {
  const _SearchBox({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _clear() {
    _input.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return TextField(
      controller: _input,
      textInputAction: TextInputAction.search,
      onChanged: (text) {
        widget.onChanged(text);
        setState(() {}); // 지우기 버튼 보이기 · 숨기기
      },
      decoration: InputDecoration(
        hintText: s.searchPlaceholder,
        prefixIcon: const Icon(Icons.search, color: AppColors.ash),
        suffixIcon: _input.text.isEmpty
            ? null
            : IconButton(
                onPressed: _clear,
                tooltip: s.searchClear,
                icon: const Icon(Icons.close, color: AppColors.ash),
              ),
      ),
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
        // 「…전통주정보」가 "전통주정 / 보"로 끊기지 않게 낱말 단위로만 줄을 바꿉니다.
        _SourceRow(s.sourceDataLabel, LinkText(keepWords(s.sourceLink(name)), url: url, fontSize: 13)),
        _SourceRow(s.sourceVersionLabel, Text(version, style: AppText.small)),
        _SourceRow(s.sourceLicenseLabel, Text(keepWords(license), style: AppText.small)),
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
