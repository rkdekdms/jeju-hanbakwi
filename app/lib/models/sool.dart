// 서버 응답을 담는 모양. docs/api.md 의 Sool · /sools · /sools/pairing · /sools/taste 와 같습니다.
// (웹 web/src/lib/sool.ts 의 type 들과 같은 모양)

/// 제주의 술 하나(공공데이터 전통주정보에서 고른 제주 양조장의 술).
class Sool {
  const Sool({
    required this.id,
    required this.name,
    required this.kind,
    required this.abv,
    required this.volumeMl,
    required this.intro,
    required this.feature,
    required this.brewery,
    required this.address,
    required this.homepage,
    this.phone = '',
    required this.awards,
    required this.lat,
    required this.lng,
    required this.locationPrecision,
    required this.imageUrl,
    required this.imageSourceUrl,
  });

  final String id;
  final String name;
  final String kind; // 원본 주종 그대로 (예: "탁주(고도)")
  final num? abv; // 도수(%), 원본에 없으면 null
  final int? volumeMl;
  final String intro; // 소개 (빈 글일 수 있음)
  final String feature; // 특징 · 어울리는 음식 (빈 글일 수 있음)
  final String brewery;
  final String address;
  final String homepage;
  final String phone; // 양조장 문의 전화(예: 064-767-9800). 없으면 ""
  final List<String> awards;
  final double? lat; // 양조장 좌표(대략 위치). 못 찾았으면 null
  final double? lng;
  final String locationPrecision; // 건물 · 도로 · 동네 · ""
  final String? imageUrl; // 웹이 가진 상품 사진 경로(예: /images/products/jeju-002.png)
  final String? imageSourceUrl; // 사진 출처(더술닷컴 상품 쪽)

  factory Sool.fromJson(Map<String, dynamic> json) => Sool(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: json['kind'] as String? ?? '',
    abv: json['abv'] as num?,
    volumeMl: (json['volume_ml'] as num?)?.toInt(),
    intro: json['intro'] as String? ?? '',
    feature: json['feature'] as String? ?? '',
    brewery: json['brewery'] as String? ?? '',
    address: json['address'] as String? ?? '',
    homepage: json['homepage'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    awards: [for (final a in (json['awards'] as List? ?? const [])) a as String],
    lat: (json['lat'] as num?)?.toDouble(),
    lng: (json['lng'] as num?)?.toDouble(),
    locationPrecision: json['location_precision'] as String? ?? '',
    imageUrl: json['image_url'] as String?,
    imageSourceUrl: json['image_source_url'] as String?,
  );
}

/// 화면 아래에 보여 줄 데이터 출처.
class SoolSource {
  const SoolSource({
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

  factory SoolSource.fromJson(Map<String, dynamic> json) => SoolSource(
    name: json['name'] as String? ?? '',
    url: json['url'] as String? ?? '',
    version: json['version'] as String? ?? '',
    license: json['license'] as String? ?? '',
    picked: json['picked'] as String? ?? '',
  );
}

/// GET /sools 응답: 술 전부(40건이라 쪽을 나누지 않음) + 출처.
class SoolList {
  const SoolList({required this.items, required this.total, required this.source});
  final List<Sool> items;
  final int total;
  final SoolSource source;

  factory SoolList.fromJson(Map<String, dynamic> json) => SoolList(
    items: [for (final e in json['items'] as List) Sool.fromJson(e as Map<String, dynamic>)],
    total: (json['total'] as num).toInt(),
    source: SoolSource.fromJson(json['source'] as Map<String, dynamic>),
  );
}

/// 음식 추천 한 건. [by] 는 누가 골랐는지("ai" · "rule"), [reason] 은 화면에 그대로 보여 줄 이유.
class SoolPick {
  const SoolPick({required this.sool, required this.score, required this.by, required this.reason});
  final Sool sool;
  final int score;
  final String by;
  final String reason;

  bool get byAi => by == 'ai';

  factory SoolPick.fromJson(Map<String, dynamic> json) => SoolPick(
    sool: Sool.fromJson(json['sool'] as Map<String, dynamic>),
    score: (json['score'] as num).toInt(),
    by: json['by'] as String? ?? 'rule',
    reason: json['reason'] as String? ?? '',
  );
}

/// GET /sools/pairing 응답. [mode] 가 "ai" 면 결과에 AI 추천이 들어 있습니다.
/// AI 추천을 얼마나 더 쓸 수 있는지(docs/api.md "AI 사용 횟수").
class AiQuota {
  const AiQuota({
    required this.freeTotal,
    required this.freeLeft,
    required this.ownKey,
    this.keyError = false,
    this.limited = false,
  });
  final int freeTotal; // 기기마다 무료 횟수(3)
  final int freeLeft; // 남은 무료 횟수
  final bool ownKey; // 이번에 내 키를 썼나
  final bool keyError; // 내 키가 틀려 AI 를 못 씀
  final bool limited; // 같은 IP 하루 한도를 넘음

  factory AiQuota.fromJson(Map<String, dynamic> json) => AiQuota(
    freeTotal: (json['free_total'] as num?)?.toInt() ?? 3,
    freeLeft: (json['free_left'] as num?)?.toInt() ?? 0,
    ownKey: json['own_key'] as bool? ?? false,
    keyError: json['key_error'] as bool? ?? false,
    limited: json['limited'] as bool? ?? false,
  );
}

class SoolPairing {
  const SoolPairing({
    required this.food,
    required this.mode,
    required this.families,
    required this.items,
    required this.total,
    this.quota,
  });
  final String food;
  final String mode;
  final List<String> families;
  final List<SoolPick> items;
  final int total;
  final AiQuota? quota; // 옛 서버는 보내지 않아 없을 수 있음

  factory SoolPairing.fromJson(Map<String, dynamic> json) => SoolPairing(
    food: json['food'] as String? ?? '',
    mode: json['mode'] as String? ?? 'rule',
    families: [for (final f in (json['families'] as List? ?? const [])) f as String],
    items: [for (final e in json['items'] as List) SoolPick.fromJson(e as Map<String, dynamic>)],
    total: (json['total'] as num).toInt(),
    quota: json['quota'] is Map<String, dynamic> ? AiQuota.fromJson(json['quota'] as Map<String, dynamic>) : null,
  );
}

/// 취향 추천 한 건. [reasons] 는 점수를 받은 까닭(화면에 그대로 보여 줌).
class SoolTastePick {
  const SoolTastePick({required this.sool, required this.score, required this.reasons});
  final Sool sool;
  final int score;
  final List<String> reasons;

  factory SoolTastePick.fromJson(Map<String, dynamic> json) => SoolTastePick(
    sool: Sool.fromJson(json['sool'] as Map<String, dynamic>),
    score: (json['score'] as num).toInt(),
    reasons: [for (final r in (json['reasons'] as List? ?? const [])) r as String],
  );
}

/// GET /sools/taste 응답.
class SoolTasteResult {
  const SoolTasteResult({required this.items, required this.total});
  final List<SoolTastePick> items;
  final int total;

  factory SoolTasteResult.fromJson(Map<String, dynamic> json) => SoolTasteResult(
    items: [for (final e in json['items'] as List) SoolTastePick.fromJson(e as Map<String, dynamic>)],
    total: (json['total'] as num).toInt(),
  );
}

/// 취향 질문 세 개의 답. 값은 docs/api.md 의 /sools/taste 쿼리 값입니다.
class TasteAnswers {
  const TasteAnswers({required this.strength, required this.taste, required this.scent});
  final String strength; // light · medium · strong
  final String taste; // sweet · sour · bitter · clean
  final String scent; // citrus · grain · herb · any

  Map<String, String> toQuery() => {'strength': strength, 'taste': taste, 'scent': scent};
}

// ---------- 술 안내 챗봇 (POST /sools/chat) ----------

/// 대화 한 줄. role 은 'user'(사용자) 또는 'bot'(챗봇). 챗봇 답에는 함께 보여 줄 술이 붙을 수 있습니다.
class ChatMessage {
  const ChatMessage({required this.role, required this.text, this.sools = const []});
  final String role;
  final String text;
  final List<Sool> sools;

  bool get isUser => role == 'user';

  /// 서버에 보내는 모양(술 카드는 빼고 글만)
  Map<String, String> toJson() => {'role': role, 'text': text};
}

class SoolChatReply {
  const SoolChatReply({required this.reply, required this.mode, required this.sools, this.quota});
  final String reply;
  final String mode; // "ai" 또는 "rule"
  final List<Sool> sools; // 답에서 이야기한 술(DB 에 있는 것만, 3가지까지)
  final AiQuota? quota;

  factory SoolChatReply.fromJson(Map<String, dynamic> json) => SoolChatReply(
    reply: json['reply'] as String? ?? '',
    mode: json['mode'] as String? ?? 'rule',
    sools: [for (final e in json['sools'] as List? ?? const []) Sool.fromJson(e as Map<String, dynamic>)],
    quota: json['quota'] is Map<String, dynamic> ? AiQuota.fromJson(json['quota'] as Map<String, dynamic>) : null,
  );
}
