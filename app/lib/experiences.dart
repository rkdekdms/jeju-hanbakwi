// 경험하기 탭의 자료 모양: 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 "곳"별로 묶은 것.
// 자료는 서버(GET /experiences, docs/api.md "경험하기")가 DB 에서 주고, 관리자 화면에서 고칩니다. 웹 lib/experiences.ts 와 같은 모양입니다.
// 같은 곳의 체험은 카드 하나에 모으고, 누르면 프로그램 · 편의 정보를 보여 줍니다. 원문에 없는 정보는 비워 두고 그리지 않습니다.

/// 카드 사진.
/// - official: 업체 공식 홈페이지 사진(저작권이 업체에 있어 git 에 없고, 웹 public/images/official/ 에만 있음. 학습용)
/// - place: 위키미디어 공용 사진(CC 라이선스) — 저작자 · 라이선스 · 원본 링크를 꼭 보여 줍니다.
/// - product: 그 양조장 술의 누끼 상품 사진(더술닷컴, git 에 없음)
class ExperiencePhoto {
  const ExperiencePhoto({
    required this.kind,
    required this.src,
    required this.alt,
    required this.credit,
    required this.license,
    required this.page,
  });
  final String kind; // official · place · product
  final String src; // 웹이 가진 경로
  final String alt;
  final String credit;
  final String license;
  final String page; // 원본 쪽 주소

  factory ExperiencePhoto.fromJson(Map<String, dynamic> json) => ExperiencePhoto(
    kind: json['kind'] as String? ?? 'place',
    src: json['src'] as String? ?? '',
    alt: json['alt'] as String? ?? '',
    credit: json['credit'] as String? ?? '',
    license: json['license'] as String? ?? '',
    page: json['page'] as String? ?? '',
  );
}

/// 체험 프로그램 하나
class ExperienceProgram {
  const ExperienceProgram({
    required this.title,
    this.what = '',
    this.duration = '',
    this.price = '',
    this.booking = '',
    this.contact = '',
  });
  final String title;
  final String what; // 무엇을 하나
  final String duration;
  final String price; // 원문 그대로
  final String booking; // 이 프로그램만의 예약 조건. 없으면 ''
  final String contact; // 이 프로그램만의 문의 전화(성읍마을처럼 체험마다 전화가 다른 곳). 없으면 ''

  factory ExperienceProgram.fromJson(Map<String, dynamic> json) => ExperienceProgram(
    title: json['title'] as String? ?? '',
    what: json['what'] as String? ?? '',
    duration: json['duration'] as String? ?? '',
    price: json['price'] as String? ?? '',
    booking: json['booking'] as String? ?? '',
    contact: json['contact'] as String? ?? '',
  );
}

/// 편의 정보("찾아가는 양조장" 안내에 있는 곳만). 원문 그대로 적습니다.
class ExperienceAmenities {
  const ExperienceAmenities({
    required this.facilities,
    required this.kids,
    required this.sameDay,
    required this.accessible,
    required this.language,
  });
  final List<String> facilities; // 편의시설
  final String kids; // 키즈존
  final String sameDay; // 당일 예약
  final String accessible; // 장애인 편의시설
  final String language; // 외국어 안내

  factory ExperienceAmenities.fromJson(Map<String, dynamic> json) => ExperienceAmenities(
    facilities: [for (final f in json['facilities'] as List? ?? const []) f as String],
    kids: json['kids'] as String? ?? '',
    sameDay: json['sameDay'] as String? ?? '',
    accessible: json['accessible'] as String? ?? '',
    language: json['language'] as String? ?? '',
  );
}

/// 체험을 운영하는 곳 하나 = 카드 하나
class ExperiencePlace {
  const ExperiencePlace({
    required this.slug,
    required this.name,
    this.area = '',
    this.kinds = const [],
    this.intro = '',
    this.address = '',
    this.contact = '',
    this.booking = '',
    this.homepage = '',
    this.instagram = '',
    this.source = '',
    this.checked = '',
    this.photo,
    this.programs = const [],
    this.amenities,
  });
  final String slug; // 웹 자세히 보기 주소(/visit/slug)와 같은 이름
  final String name;
  final String area;
  final List<String> kinds; // 무슨 체험을 하는지 짧게(카드 앞면 꼬리표)
  final String intro; // 없으면 ''
  final String address; // 원문에 없으면 ''
  final String contact; // 대표 문의 전화. 체험마다 다르면 '' (프로그램 쪽에 적음)
  final String booking;
  final String homepage; // 없으면 ''
  final String instagram; // 없으면 ''
  final String source; // 프로그램 · 요금을 옮긴 원문 주소. 없으면 ''
  final String checked; // 원문을 확인한 날(YYYY-MM-DD). 없으면 ''
  final ExperiencePhoto? photo; // 관리자가 새로 넣은 곳은 사진이 없을 수 있음
  final List<ExperienceProgram> programs;
  final ExperienceAmenities? amenities; // 원문에 없으면 null

  factory ExperiencePlace.fromJson(Map<String, dynamic> json) => ExperiencePlace(
    slug: json['slug'] as String,
    name: json['name'] as String,
    area: json['area'] as String? ?? '',
    kinds: [for (final k in json['kinds'] as List? ?? const []) k as String],
    intro: json['intro'] as String? ?? '',
    address: json['address'] as String? ?? '',
    contact: json['contact'] as String? ?? '',
    booking: json['booking'] as String? ?? '',
    homepage: json['homepage'] as String? ?? '',
    instagram: json['instagram'] as String? ?? '',
    source: json['source'] as String? ?? '',
    checked: json['checked'] as String? ?? '',
    photo: json['photo'] == null ? null : ExperiencePhoto.fromJson(json['photo'] as Map<String, dynamic>),
    programs: [
      for (final p in json['programs'] as List? ?? const []) ExperienceProgram.fromJson(p as Map<String, dynamic>),
    ],
    amenities: json['amenities'] == null
        ? null
        : ExperienceAmenities.fromJson(json['amenities'] as Map<String, dynamic>),
  );
}

/// GET /experiences 응답. checked 는 곳들 가운데 가장 최근에 확인한 날.
class ExperienceList {
  const ExperienceList({required this.items, required this.checked});
  final List<ExperiencePlace> items;
  final String checked;

  factory ExperienceList.fromJson(Map<String, dynamic> json) => ExperienceList(
    items: [for (final p in json['items'] as List) ExperiencePlace.fromJson(p as Map<String, dynamic>)],
    checked: json['checked'] as String? ?? '',
  );
}

/// 프로그램을 모두 합친 수. 화면 위쪽 요약("체험 8가지 · 4곳")에 씁니다.
int programCount(List<ExperiencePlace> places) => places.fold(0, (sum, p) => sum + p.programs.length);

/// 전화 걸기 주소. "064-787-5046" → "tel:0647875046" (웹 lib/sool.ts 의 telHref 와 같음)
String telUri(String contact) => 'tel:${contact.replaceAll(RegExp(r'[^0-9]'), '')}';
