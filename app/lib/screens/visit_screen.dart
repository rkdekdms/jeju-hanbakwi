import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../experiences.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/site_footer.dart';
import '../widgets/state_views.dart';
import '../widgets/web_photo.dart';

/// 경험하기 탭(웹 /visit): 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 공식 안내 그대로 보여 줍니다.
/// 데이터는 앱 안의 임시 데이터(experiences.dart · experiences_en.dart)라 서버를 부르지 않습니다.
/// 요금 · 시간은 바뀔 수 있어 카드마다 원문 링크를, 위에는 확인한 날을 둡니다.
class VisitScreen extends StatelessWidget {
  const VisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final items = experiencesOf(s.lang);
    final places = placesOf(items);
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
                SectionHead(title: s.visitTitle, lead: s.visitLead, big: true),
                const SizedBox(height: 8),
                Text(
                  '${s.visitCount(items.length, places.length)} · ${s.visitChecked(experiencesChecked)}',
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
                      children: [for (final e in items) SizedBox(width: width, child: _ExperienceCard(e))],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(s.visitNotice, style: AppText.small),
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

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard(this.exp);
  final Experience exp;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final photo = exp.photo;
    final credit = photo.kind == 'official'
        ? s.officialPhotoCredit(photo.credit)
        : s.placePhotoCredit(photo.credit, photo.license);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 공식 사진은 git 에 없어 웹에 파일이 없을 수 있습니다. 그때는 사진 자리에 곳 이름만 보여 줍니다.
          SizedBox(
            height: 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                WebPhoto(path: photo.src, semanticLabel: photo.alt, fallback: PhotoPlaceholder(exp.place)),
                PhotoBadge(credit, url: photo.page),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${exp.place} · ${exp.area}',
                  style: const TextStyle(fontSize: 13, letterSpacing: 1.5, color: AppColors.amber),
                ),
                const SizedBox(height: 6),
                Text(exp.title, style: AppText.section),
                const SizedBox(height: 12),
                Text(exp.what, style: const TextStyle(color: AppColors.ivoryMuted, height: 1.6)),
                const SizedBox(height: 16),
                _Info(s.visitDuration, Text(exp.duration)),
                _Info(s.visitPrice, Text(exp.price)),
                _Info(s.visitBooking, Text(exp.booking)),
                _Info(s.visitContact, LinkText(exp.contact, url: telUri(exp.contact))),
                if (exp.address.isNotEmpty) _Info(s.visitAddress, Text(exp.address)),
                const SizedBox(height: 8),
                const Divider(height: 1),
                LinkText(s.visitSource, url: exp.source),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 왼쪽 이름 · 오른쪽 값 한 줄(웹의 dl 표).
class _Info extends StatelessWidget {
  const _Info(this.label, this.value);
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 영어 이름(Booking · Contact)도 한 줄에 들어가도록 한국어 때보다 조금 넓게 둡니다.
          SizedBox(
            width: 72,
            child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.ash)),
          ),
          Expanded(
            child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 14, height: 1.5), child: value),
          ),
        ],
      ),
    );
  }
}
