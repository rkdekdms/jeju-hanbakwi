import 'dart:convert';
import 'dart:io';

import 'package:jeju_hanbakwi/admin_experience_form.dart';
import 'package:jeju_hanbakwi/admin_ai.dart';
import 'package:jeju_hanbakwi/admin_form.dart';
import 'package:jeju_hanbakwi/paging.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/experiences.dart';
import 'package:jeju_hanbakwi/models/sool.dart';

/// 테스트에서 쓰는 술 JSON (docs/api.md 의 Sool 모양). 진짜 40건은 서버(DB)에 있습니다.
Map<String, dynamic> soolJson({
  String id = 'jeju-002',
  String name = '귀감',
  String kind = '증류주',
  num? abv = 25,
  int? volumeMl = 350,
  String intro = '제품 소개 글',
  String brewery = '시트러스',
  String address = '제주특별자치도 서귀포시 남원읍 신례천로46',
  double? lat = 33.299411,
  double? lng = 126.625653,
  String? imageUrl = '/images/products/jeju-002.png',
  List<String> awards = const ['2023 몽드셀렉션 금상'],
}) => {
  'id': id,
  'name': name,
  'kind': kind,
  'abv': abv,
  'volume_ml': volumeMl,
  'intro': intro,
  'feature': '특징 · 어울리는 음식',
  'brewery': brewery,
  'address': address,
  'homepage': 'https://example.com',
  'phone': '064-767-9800',
  'awards': awards,
  'lat': lat,
  'lng': lng,
  'location_precision': '동네',
  'image_url': imageUrl,
  'image_source_url': 'https://thesool.com/front/find/M000000082/view.do?productId=PR00000503',
};

Sool sool(String id, String kind, {String address = '제주 제주시', String brewery = '양조장', double? lat, double? lng}) =>
    Sool.fromJson(
      soolJson(id: id, name: id, kind: kind, address: address, brewery: brewery, lat: lat, lng: lng, imageUrl: null),
    );

Map<String, dynamic> soolListJson(List<Map<String, dynamic>> items) => {
  'items': items,
  'total': items.length,
  'source': {
    'name': '한국농수산식품유통공사_전통주정보',
    'url': 'https://www.data.go.kr/data/15048755/fileData.do',
    'version': '2024-01-01',
    'license': '이용허락범위 제한 없음',
    'picked': '제주 양조장 40건',
  },
};

/// 서버 없이 화면 · 컨트롤러를 시험하기 위한 가짜 ApiClient. 어떤 값으로 불렸는지 기록합니다.
class FakeApi extends ApiClient {
  FakeApi({List<Map<String, dynamic>>? sools, this.fail = false})
    : sools =
          sools ??
          [
            soolJson(id: 'jeju-001', name: '오메기술', kind: '약주', abv: 13, lat: 33.39, lng: 126.80),
            soolJson(id: 'jeju-002', name: '귀감', kind: '증류주', lat: 33.299411, lng: 126.625653),
            soolJson(id: 'jeju-003', name: '감귤 막걸리', kind: '탁주(저도)', abv: 6, lat: 33.299411, lng: 126.625653),
          ],
      super(baseUrl: 'http://fake');

  final List<Map<String, dynamic>> sools;

  /// true 면 모든 요청이 "서버에 연결할 수 없어요" 로 실패합니다(서버가 꺼진 상황).
  bool fail;

  final List<String> pairingCalls = [];

  /// 음식 추천을 부를 때 받은 기기 번호 · 내 키(헤더로 갈 값)
  final List<({String? deviceId, String? apiKey})> pairingAuth = [];

  /// 음식 추천 응답에 넣을 quota. null 이면 넣지 않음(옛 서버처럼)
  Map<String, dynamic>? quota;
  final List<TasteAnswers> tasteCalls = [];

  /// 술 주소를 부를 때마다 받은 언어(언어를 바꾸면 다시 부르는지 볼 때 씀)
  final List<AppLang> langCalls = [];

  void _maybeFail() {
    if (fail) throw const ApiException('서버에 연결할 수 없어요. 서버가 켜져 있는지 확인해 주세요.');
  }

  @override
  Future<SoolList> getSools({AppLang lang = AppLang.ko}) async {
    langCalls.add(lang);
    _maybeFail();
    return SoolList.fromJson(soolListJson(sools));
  }

  /// 경험하기를 부를 때마다 받은 언어
  final List<AppLang> experienceLangs = [];

  /// 경험하기 응답. 기본은 서버의 처음 자료(api/data/experiences.json, 4곳 · 체험 8가지)를 그대로 읽어 씁니다.
  List<Map<String, dynamic>> experiences = [
    for (final p in jsonDecode(File('../api/data/experiences.json').readAsStringSync()) as List)
      p as Map<String, dynamic>,
  ];

  @override
  Future<ExperienceList> getExperiences({AppLang lang = AppLang.ko}) async {
    experienceLangs.add(lang);
    _maybeFail();
    final checked = [for (final p in experiences) p['checked'] as String? ?? '']..sort();
    return ExperienceList.fromJson({'items': experiences, 'checked': checked.isEmpty ? '' : checked.last});
  }

  @override
  Future<SoolPairing> getPairing(String food, {AppLang lang = AppLang.ko, String? deviceId, String? apiKey}) async {
    langCalls.add(lang);
    pairingCalls.add(food);
    pairingAuth.add((deviceId: deviceId, apiKey: apiKey));
    _maybeFail();
    final items = food == '아이스크림'
        ? <Map<String, dynamic>>[]
        : [
            {'sool': sools[1], 'score': 3, 'by': 'ai', 'reason': '감귤 향이 산뜻해요'},
            {'sool': sools[0], 'score': 2, 'by': 'rule', 'reason': '직접 언급: $food'},
          ];
    return SoolPairing.fromJson({
      'food': food,
      'mode': 'ai',
      'families': <String>[],
      'items': items,
      'total': items.length,
      'quota': ?quota,
    });
  }

  /// 관리자 비밀번호(이 값이면 통과). 숨긴 술 id 와 저장한 값을 기록합니다.
  static const adminPassword = 'test-admin';
  final Set<String> hiddenIds = {};
  final List<({String? id, Map<String, dynamic> input})> adminSaves = [];

  void _checkAdmin(String password) {
    _maybeFail();
    if (password != adminPassword) throw const ApiException('관리자 비밀번호가 맞지 않아요.', statusCode: 401);
  }

  AdminSool _adminSool(Map<String, dynamic> json) =>
      AdminSool.fromJson({...json, 'hidden': hiddenIds.contains(json['id'])});

  @override
  Future<void> adminCheck(String password) async => _checkAdmin(password);

  @override
  Future<CursorPage<AdminSool>> adminListSools(
    String password, {
    String q = '',
    String status = 'all',
    String? cursor,
    int limit = pageSize,
  }) async {
    _checkAdmin(password);
    listCalls.add((cursor: cursor, limit: limit));
    return _page(
      [
        for (final json in sools)
          if ((json['name'] as String).contains(q) &&
              (status == 'all' || (status == 'hidden') == hiddenIds.contains(json['id'])))
            _adminSool(json),
      ],
      (s) => s.sool.id,
      cursor,
      limit,
    );
  }

  /// 관리자 찾기 호출 기록(커서 · limit)
  final List<({String? cursor, int limit})> listCalls = [];

  /// 진짜 서버처럼 limit 개씩. 가짜의 커서는 마지막 줄 열쇠 그대로, 'bad' 면 400.
  CursorPage<T> _page<T>(List<T> all, String Function(T) keyOf, String? cursor, int limit) {
    if (cursor == 'bad') throw ApiException('cursor 가 맞지 않습니다.', statusCode: 400);
    final start = cursor == null ? 0 : all.indexWhere((e) => keyOf(e) == cursor) + 1;
    final items = all.skip(start).take(limit).toList();
    final more = start + items.length < all.length;
    return CursorPage(items, total: all.length, nextCursor: more ? keyOf(items.last) : null);
  }

  @override
  Future<AdminSool> adminSaveSool(String password, Map<String, dynamic> input, {String? id}) async {
    _checkAdmin(password);
    adminSaves.add((id: id, input: input));
    final json = {...soolJson(id: id ?? 'jeju-099'), ...input};
    if (id == null) {
      sools.add(json);
    } else {
      sools[sools.indexWhere((s) => s['id'] == id)] = json;
    }
    return _adminSool(json);
  }

  @override
  Future<AdminSool> adminSetHidden(String password, String id, {required bool hidden}) async {
    _checkAdmin(password);
    hidden ? hiddenIds.add(id) : hiddenIds.remove(id);
    return _adminSool(sools.firstWhere((s) => s['id'] == id));
  }

  // 선물 고르기: 마지막으로 받은 글과 가짜 답(첫 술 하나)
  String? lastWish;

  @override
  Future<SoolPairing> getGift(String wish, {AppLang lang = AppLang.ko, String? deviceId, String? apiKey}) async {
    _maybeFail();
    lastWish = wish;
    final pick = SoolPick(sool: Sool.fromJson(sools.first), score: 3, by: 'ai', reason: '순해서 선물로 좋아요');
    return SoolPairing(food: wish, mode: 'ai', families: const [], items: [pick], total: 1, quota: null);
  }

  // 관리자 > AI 비서: 가짜 계획 한 건을 주고, 반영한 일을 기록합니다.
  final List<AiAction> aiApplied = [];

  @override
  Future<AiPlan> adminAiPlan(String password, String message) async {
    _checkAdmin(password);
    return const AiPlan(
      reply: '소개를 다듬을게요.',
      actions: [
        AiAction(op: 'sool_update', target: 'jeju-001', label: '오메기술 소개 다듬기', fields: {'intro': '새 소개'}, error: ''),
        AiAction(op: 'sool_update', target: 'nope', label: '없는 술', fields: {'intro': 'x'}, error: '없는 술입니다.'),
      ],
    );
  }

  @override
  Future<List<AiResult>> adminAiApply(String password, List<AiAction> actions) async {
    _checkAdmin(password);
    aiApplied.addAll(actions);
    return [for (final a in actions) AiResult(label: a.label, ok: true, detail: '')];
  }

  // 관리자 > 체험: 숨긴 slug 와 저장한 값을 기록합니다.
  final Set<String> hiddenSlugs = {};
  final List<({String? slug, Map<String, dynamic> input})> experienceSaves = [];

  AdminExperience _adminExperience(Map<String, dynamic> json) =>
      AdminExperience.fromJson({...json, 'hidden': hiddenSlugs.contains(json['slug'])});

  @override
  Future<CursorPage<AdminExperience>> adminListExperiences(
    String password, {
    String q = '',
    String status = 'all',
    String? cursor,
    int limit = pageSize,
  }) async {
    _checkAdmin(password);
    return _page(
      [
        for (final json in experiences)
          if ((json['name'] as String).contains(q) &&
              (status == 'all' || (status == 'hidden') == hiddenSlugs.contains(json['slug'])))
            _adminExperience(json),
      ],
      (p) => p.place.slug,
      cursor,
      limit,
    );
  }

  @override
  Future<AdminExperience> adminSaveExperience(String password, Map<String, dynamic> input, {String? slug}) async {
    _checkAdmin(password);
    experienceSaves.add((slug: slug, input: input));
    if (slug == null) {
      final json = {...input, 'photo': null, 'amenities': null};
      experiences = [...experiences, json];
      return _adminExperience(json);
    }
    final i = experiences.indexWhere((p) => p['slug'] == slug);
    final json = {...experiences[i], ...input};
    experiences = [...experiences]..[i] = json;
    return _adminExperience(json);
  }

  @override
  Future<AdminExperience> adminSetExperienceHidden(String password, String slug, {required bool hidden}) async {
    _checkAdmin(password);
    hidden ? hiddenSlugs.add(slug) : hiddenSlugs.remove(slug);
    return _adminExperience(experiences.firstWhere((p) => p['slug'] == slug));
  }

  /// 챗봇에 보낸 대화(서버로 갈 모양)
  final List<List<ChatMessage>> chatCalls = [];

  @override
  Future<SoolChatReply> postChat(
    List<ChatMessage> messages, {
    AppLang lang = AppLang.ko,
    String? deviceId,
    String? apiKey,
  }) async {
    langCalls.add(lang);
    chatCalls.add(messages);
    _maybeFail();
    return SoolChatReply.fromJson({
      'reply': '${messages.last.text}에 대한 답이에요.',
      'mode': 'rule',
      'sools': [sools[1]],
      'quota': ?quota,
    });
  }

  @override
  Future<SoolTasteResult> getTaste(TasteAnswers answers, {AppLang lang = AppLang.ko}) async {
    langCalls.add(lang);
    tasteCalls.add(answers);
    _maybeFail();
    return SoolTasteResult.fromJson({
      'items': [
        {
          'sool': sools[1],
          'score': 7,
          'reasons': ['도수 25도(진하게)', "소개 글에 '깔끔'"],
        },
      ],
      'total': 1,
    });
  }
}
