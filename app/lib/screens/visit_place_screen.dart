import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../experiences.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/state_views.dart';
import '../widgets/web_photo.dart';

/// 경험하기 > 곳 하나의 자세히 보기(웹 /visit/slug). 목록 카드를 누르면 들어옵니다.
/// 위: 큰 사진 · 지역 · 이름 · 소개 · 꼬리표 · 문의 · 예약 · 주소 · 홈페이지/인스타그램 로고.
/// 아래: 체험 프로그램마다 시간 · 요금 · 조건, 원문에 있으면 편의 정보, 원문 링크.
class VisitPlaceScreen extends StatelessWidget {
  const VisitPlaceScreen({super.key, required this.place});
  final ExperiencePlace place;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(place.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          CenteredBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(AppRadius.soft), child: PlacePhoto(place, height: 260)),
                const SizedBox(height: 20),
                Text(place.area, style: AppText.eyebrow),
                const SizedBox(height: 6),
                Text(place.name, style: AppText.section.copyWith(fontSize: 28)),
                if (place.intro.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(place.intro, style: const TextStyle(color: AppColors.ivoryMuted, height: 1.6)),
                ],
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final k in place.kinds) PlaceTag(k)]),
                const SizedBox(height: 20),
                const Divider(height: 1),
                const SizedBox(height: 16),
                if (place.contact.isNotEmpty)
                  _Info(s.visitContact, LinkText(place.contact, url: telUri(place.contact))),
                if (place.booking.isNotEmpty) _Info(s.visitBooking, Text(place.booking)),
                if (place.address.isNotEmpty) _Info(s.visitAddress, Text(place.address)),
                // 홈페이지 · 인스타그램은 글자 대신 로고 버튼(웹 PlaceLinks 와 같은 모양)
                if (place.homepage.isNotEmpty || place.instagram.isNotEmpty) ...[
                  const SizedBox(height: 8),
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
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 24),
                Text('${s.visitProgramsTitle} ${place.programs.length}', style: AppText.section),
                const SizedBox(height: 12),
                for (final p in place.programs) _ProgramBox(p),
                if (place.amenities != null) ...[const SizedBox(height: 12), _AmenitiesBox(place.amenities!)],
                const Divider(height: 1),
                const SizedBox(height: 12),
                if (place.source.isNotEmpty) LinkText(s.visitSource, url: place.source),
                const SizedBox(height: 4),
                if (place.checked.isNotEmpty) Text(s.visitChecked(place.checked), style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 곳 사진 + 출처 꼬리표. 공식 · 상품 사진은 git 에 없어 웹에 파일이 없을 수 있어, 그때는 곳 이름만 보여 줍니다.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto(this.place, {super.key, required this.height});
  final ExperiencePlace place;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final photo = place.photo;
    // 사진이 없는 곳(관리자가 새로 넣은 곳)은 사진을 못 불러온 때와 같이 이름만
    if (photo == null) return SizedBox(height: height, child: PhotoPlaceholder(place.name));
    final credit = switch (photo.kind) {
      'official' => s.officialPhotoCredit(photo.credit),
      'product' => s.productPhotoCredit,
      _ => s.placePhotoCredit(photo.credit, photo.license),
    };
    return SizedBox(
      height: height,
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

/// 무슨 체험을 하는지 꼬리표(목록 카드 · 자세히 보기에서 함께 씀)
class PlaceTag extends StatelessWidget {
  const PlaceTag(this.label, {super.key});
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
