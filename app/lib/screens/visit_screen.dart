import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../experiences.dart';
import '../theme.dart';
import '../widgets/state_views.dart';
import 'visit_place_screen.dart';

/// 경험하기 탭(웹 /visit): 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 "곳"마다 카드 하나로 보여 줍니다.
/// 목록 카드는 간단히(사진 · 지역 · 이름 · 한 줄 소개 · 꼬리표), 누르면 자세히 보기(VisitPlaceScreen)에서 프로그램 · 편의 정보.
/// 데이터는 앱 안의 임시 데이터(experiences.dart · experiences_en.dart)라 서버를 부르지 않습니다.
class VisitScreen extends StatelessWidget {
  const VisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final places = experiencesOf(s.lang);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
      children: [
        CenteredBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHead(title: s.visitTitle, lead: s.visitLead, big: true),
              const SizedBox(height: 8),
              Text(
                '${s.visitCount(programCount(places), places.length)} · ${s.visitChecked(experiencesChecked)}',
                style: AppText.small,
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, c) {
                  const gap = 24.0;
                  final columns = c.maxWidth >= 700 ? 2 : 1;
                  final width = (c.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [for (final p in places) SizedBox(width: width, child: _PlaceCard(p))],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(s.visitNotice, style: AppText.small),
            ],
          ),
        ),
      ],
    );
  }
}

/// 목록 카드: 사진 · 지역 · 이름 · 한 줄 소개 · 꼬리표만(웹 목록과 같음). 누르면 자세히 보기로 들어갑니다.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard(this.place);
  final ExperiencePlace place;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VisitPlaceScreen(place: place))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 목록에서는 카드 전체가 버튼이라 사진 출처는 글자로만 보이고, 원문 링크는 자세히 보기에서 누릅니다.
            IgnorePointer(child: PlacePhoto(place, height: 200)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.area, style: AppText.eyebrow),
                  const SizedBox(height: 6),
                  Text(place.name, style: AppText.section),
                  if (place.intro.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      place.intro,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.ivoryMuted, height: 1.6),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // 체험 종류는 테두리 없는 한 줄 글로: 위 글과 왼쪽 끝이 맞고, 길면 글자를 줄여 한 줄에 둡니다.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      place.kinds.join('  ·  '),
                      maxLines: 1,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ivory),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${s.visitPrograms(place.programs.length)} →',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.amber),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
