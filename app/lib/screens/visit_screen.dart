import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../experiences.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/state_views.dart';
import '../widgets/web_photo.dart';

/// 경험하기 탭(웹 /visit): 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 "곳"마다 카드 하나로 보여 줍니다.
/// 카드 앞면은 무슨 체험을 하는지(꼬리표) · 문의 · 예약 · 링크, "체험 프로그램 N가지 보기"를 누르면 프로그램과 편의 정보.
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

class _PlaceCard extends StatefulWidget {
  const _PlaceCard(this.place);
  final ExperiencePlace place;

  @override
  State<_PlaceCard> createState() => _PlaceCardState();
}

class _PlaceCardState extends State<_PlaceCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final place = widget.place;
    final photo = place.photo;
    final credit = switch (photo.kind) {
      'official' => s.officialPhotoCredit(photo.credit),
      'product' => s.productPhotoCredit,
      _ => s.placePhotoCredit(photo.credit, photo.license),
    };
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 공식 · 상품 사진은 git 에 없어 웹에 파일이 없을 수 있습니다. 그때는 사진 자리에 곳 이름만 보여 줍니다.
          SizedBox(
            height: 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                WebPhoto(
                  path: photo.src,
                  semanticLabel: photo.alt,
                  fit: photo.kind == 'product' ? BoxFit.contain : BoxFit.cover,
                  fallback: PhotoPlaceholder(place.name),
                ),
                PhotoBadge(credit, url: photo.page),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place.area, style: AppText.eyebrow),
                const SizedBox(height: 6),
                Text(place.name, style: AppText.section),
                if (place.intro.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(place.intro, style: const TextStyle(color: AppColors.ivoryMuted, height: 1.6)),
                ],
                const SizedBox(height: 12),
                // 무슨 체험을 하는지 한눈에
                Wrap(spacing: 8, runSpacing: 8, children: [for (final k in place.kinds) _Tag(k)]),
                const SizedBox(height: 16),
                if (place.contact.isNotEmpty)
                  _Info(s.visitContact, LinkText(place.contact, url: telUri(place.contact))),
                _Info(s.visitBooking, Text(place.booking)),
                if (place.address.isNotEmpty) _Info(s.visitAddress, Text(place.address)),
                const SizedBox(height: 4),
                const Divider(height: 1),
                InkWell(
                  onTap: () => setState(() => _open = !_open),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.visitPrograms(place.programs.length),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Icon(_open ? Icons.expand_less : Icons.expand_more, color: AppColors.ash),
                      ],
                    ),
                  ),
                ),
                if (_open) ...[
                  for (final p in place.programs) _ProgramBox(p),
                  if (place.amenities != null) _AmenitiesBox(place.amenities!),
                ],
                const Divider(height: 1),
                const SizedBox(height: 12),
                // 홈페이지 · 인스타그램은 글자 대신 로고 버튼(웹 PlaceLinks 와 같은 모양)
                Row(
                  children: [
                    if (place.homepage.isNotEmpty)
                      _LogoButton(
                        label: s.visitHomepage,
                        url: place.homepage,
                        child: const Icon(Icons.language, size: 22),
                      ),
                    if (place.instagram.isNotEmpty)
                      _LogoButton(label: s.visitInstagram, url: place.instagram, child: const _InstagramLogo()),
                    const Spacer(),
                    LinkText(s.visitSource, url: place.source),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 동그란 로고 버튼. 화면 읽기 프로그램에는 label("홈페이지" 등)을 읽어 줍니다.
class _LogoButton extends StatelessWidget {
  const _LogoButton({required this.label, required this.url, required this.child});
  final String label;
  final String url;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Tooltip(
        message: label,
        child: Semantics(
          label: label,
          button: true,
          excludeSemantics: true,
          child: OutlinedButton(
            onPressed: () => openLink(context, url),
            style: OutlinedButton.styleFrom(
              shape: const CircleBorder(),
              fixedSize: const Size(44, 44),
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
              foregroundColor: AppColors.ivoryMuted,
              side: const BorderSide(color: AppColors.nightLine),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// 인스타그램 로고: 둥근 네모 + 동그라미 + 오른쪽 위 점. 패키지를 더하지 않으려고 위젯으로 그립니다.
class _InstagramLogo extends StatelessWidget {
  const _InstagramLogo();

  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color ?? AppColors.ivoryMuted;
    return SizedBox(
      width: 20,
      height: 20,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 1.8),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          Center(
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1.8),
              ),
            ),
          ),
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              width: 2.4,
              height: 2.4,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.nightLine),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.ivoryMuted)),
    );
  }
}

class _ProgramBox extends StatelessWidget {
  const _ProgramBox(this.program);
  final ExperienceProgram program;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(color: AppColors.nightRaised, borderRadius: BorderRadius.circular(AppRadius.soft)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(program.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(program.what, style: const TextStyle(fontSize: 14, color: AppColors.ivoryMuted, height: 1.5)),
          const SizedBox(height: 8),
          _Info(s.visitDuration, Text(program.duration)),
          _Info(s.visitPrice, Text(program.price)),
          if (program.booking.isNotEmpty) _Info(s.visitBooking, Text(program.booking)),
          if (program.contact.isNotEmpty)
            _Info(s.visitContact, LinkText(program.contact, url: telUri(program.contact))),
        ],
      ),
    );
  }
}

class _AmenitiesBox extends StatelessWidget {
  const _AmenitiesBox(this.amenities);
  final ExperienceAmenities amenities;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.visitAmenities,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ash),
          ),
          const SizedBox(height: 8),
          _Info(s.visitFacilities, Text(amenities.facilities.join(' · ')), labelWidth: 100),
          _Info(s.visitKids, Text(amenities.kids), labelWidth: 100),
          _Info(s.visitSameDay, Text(amenities.sameDay), labelWidth: 100),
          _Info(s.visitAccessible, Text(amenities.accessible), labelWidth: 100),
          _Info(s.visitLanguage, Text(amenities.language), labelWidth: 100),
        ],
      ),
    );
  }
}

/// 왼쪽 이름 · 오른쪽 값 한 줄(웹의 dl 표).
class _Info extends StatelessWidget {
  const _Info(this.label, this.value, {this.labelWidth = 72});
  final String label;
  final Widget value;

  // 영어 이름(Booking · Contact)도 한 줄에 들어가도록 한국어 때보다 조금 넓게 둡니다. 편의 정보 이름은 더 길어 더 넓게.
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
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
