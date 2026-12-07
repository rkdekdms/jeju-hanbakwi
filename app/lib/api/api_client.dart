// 서버와 통하는 유일한 문: 화면과 컨트롤러는 http 를 직접 부르지 않고 여기 메서드만 씁니다.
// 새 서버 주소를 쓰려면 docs/api.md 를 먼저 고치고 이 파일에 메서드를 하나 더하세요.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../app_lang.dart';
import '../admin_ai.dart';
import '../admin_experience_form.dart';
import '../admin_form.dart';
import '../config.dart';
import '../experiences.dart';
import '../models/sool.dart';
import '../paging.dart';

/// 서버가 돌려준 오류(또는 서버에 닿지 못한 상황)를 한국어 메시지로 담습니다.
class ApiException implements Exception {
  final String message;
  final int? statusCode; // 서버에 닿지 못했으면 null

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// 서버(FastAPI)와 통하는 **유일한 문**. docs/api.md 의 술 주소를 하나씩 메서드로 만들었습니다.
/// 서버 오류는 모두 한국어 메시지를 담은 [ApiException] 으로 바뀌어 나옵니다.
/// [client] 를 밖에서 넣을 수 있게 해 두면 테스트에서 가짜 서버를 꽂을 수 있습니다.
class ApiClient {
  final http.Client _client;
  final String baseUrl;

  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? Config.apiUrl;

  // 술 주소는 모두 [lang] 을 받습니다(docs/api.md "술 주소의 언어"). 영어면 술 이름 · 소개 같은 글이 영어로 옵니다.

  /// 제주의 술 전부 (GET /sools)
  Future<SoolList> getSools({AppLang lang = AppLang.ko}) async =>
      SoolList.fromJson(await _get('/sools', query: _langQuery(lang)) as Map<String, dynamic>);

  /// 경험하기: 체험하는 곳 전부 (GET /experiences). 숨긴 곳은 서버가 빼고 줍니다.
  Future<ExperienceList> getExperiences({AppLang lang = AppLang.ko}) async =>
      ExperienceList.fromJson(await _get('/experiences', query: _langQuery(lang)) as Map<String, dynamic>);

  /// 술 하나 (GET /sools/{id}). 없으면 ApiException(404).
  Future<Sool> getSool(String id, {AppLang lang = AppLang.ko}) async =>
      Sool.fromJson(await _get('/sools/${Uri.encodeComponent(id)}', query: _langQuery(lang)) as Map<String, dynamic>);

  /// 음식에 어울리는 술 (GET /sools/pairing?food=). 음식 이름은 normalizeFood 로 다듬어서 넘깁니다.
  /// [deviceId] 는 무료 AI 횟수를 세는 기기 번호, [apiKey] 는 사용자가 넣은 자기 키. 둘 다 헤더로 보냅니다(주소에 키가 남지 않게).
  Future<SoolPairing> getPairing(String food, {AppLang lang = AppLang.ko, String? deviceId, String? apiKey}) async =>
      SoolPairing.fromJson(
        await _get(
              '/sools/pairing',
              query: {'food': food, ..._langQuery(lang)},
              headers: {'X-Device-Id': ?deviceId, 'X-Gemini-Key': ?apiKey},
            )
            as Map<String, dynamic>,
      );

  /// 선물로 어울리는 술 (GET /sools/gift?wish=). 음식 추천과 같은 무료 횟수 · 자기 키 규칙을 씁니다.
  Future<SoolPairing> getGift(String wish, {AppLang lang = AppLang.ko, String? deviceId, String? apiKey}) async =>
      SoolPairing.fromJson(
        await _get(
              '/sools/gift',
              query: {'wish': wish, ..._langQuery(lang)},
              headers: {'X-Device-Id': ?deviceId, 'X-Gemini-Key': ?apiKey},
            )
            as Map<String, dynamic>,
      );

  /// 취향으로 고른 술 (GET /sools/taste?strength=&taste=&scent=)
  Future<SoolTasteResult> getTaste(TasteAnswers answers, {AppLang lang = AppLang.ko}) async => SoolTasteResult.fromJson(
    await _get('/sools/taste', query: {...answers.toQuery(), ..._langQuery(lang)}) as Map<String, dynamic>,
  );

  /// 술 안내 챗봇 (POST /sools/chat). [messages] 는 historyForServer 로 다듬어서 넘깁니다.
  Future<SoolChatReply> postChat(
    List<ChatMessage> messages, {
    AppLang lang = AppLang.ko,
    String? deviceId,
    String? apiKey,
  }) async => SoolChatReply.fromJson(
    await _send(
          '/sools/chat',
          query: _langQuery(lang),
          headers: {'X-Device-Id': ?deviceId, 'X-Gemini-Key': ?apiKey},
          body: {
            'messages': [for (final m in messages) m.toJson()],
          },
        )
        as Map<String, dynamic>,
  );

  // ---- 관리자 (docs/api.md "관리자"). 비밀번호는 X-Admin-Password 헤더로만 보냅니다. ----

  Map<String, String> _admin(String password) => {'X-Admin-Password': password};

  /// 비밀번호 확인 (GET /admin/check). 틀리면 ApiException(401).
  Future<void> adminCheck(String password) => _send('/admin/check', headers: _admin(password));

  /// 관리자 AI: 말을 일 목록으로 (POST /admin/ai/plan). DB 는 바뀌지 않습니다.
  Future<AiPlan> adminAiPlan(String password, String message) async => AiPlan.fromJson(
    await _send('/admin/ai/plan', headers: _admin(password), body: {'message': message}) as Map<String, dynamic>,
  );

  /// 관리자 AI: 확인한 일 반영 (POST /admin/ai/apply)
  Future<List<AiResult>> adminAiApply(String password, List<AiAction> actions) async {
    final json =
        await _send('/admin/ai/apply', headers: _admin(password), body: {'actions': [for (final a in actions) a.toJson()]})
            as Map<String, dynamic>;
    return [for (final r in json['results'] as List) AiResult.fromJson(r as Map<String, dynamic>)];
  }

  /// 찾기 주소의 쿼리. cursor 는 앞 응답의 nextCursor(처음 쪽은 null)
  Map<String, String> _listQuery(String q, String status, String? cursor, int limit) => {
    'status': status,
    'limit': '$limit',
    if (q.trim().isNotEmpty) 'q': q.trim(),
    if (cursor != null) 'cursor': cursor,
  };

  /// 술 찾기 — 숨긴 술 포함, limit 개씩 (GET /admin/sools?q=&status=&cursor=&limit=)
  Future<CursorPage<AdminSool>> adminListSools(
    String password, {
    String q = '',
    String status = 'all',
    String? cursor,
    int limit = pageSize,
  }) async => CursorPage.fromJson(
    await _send('/admin/sools', query: _listQuery(q, status, cursor, limit), headers: _admin(password))
        as Map<String, dynamic>,
    AdminSool.fromJson,
  );

  /// 술 넣기(id 없음, POST) · 고치기(PUT)
  Future<AdminSool> adminSaveSool(String password, Map<String, dynamic> input, {String? id}) async =>
      AdminSool.fromJson(
        await _send(
              id == null ? '/admin/sools' : '/admin/sools/${Uri.encodeComponent(id)}',
              headers: _admin(password),
              body: input,
              method: id == null ? 'POST' : 'PUT',
            )
            as Map<String, dynamic>,
      );

  /// 숨기기(DELETE) · 되살리기(POST …/restore)
  Future<AdminSool> adminSetHidden(String password, String id, {required bool hidden}) async {
    final path = '/admin/sools/${Uri.encodeComponent(id)}';
    final json = hidden
        ? await _send(path, headers: _admin(password), method: 'DELETE')
        : await _send('$path/restore', headers: _admin(password), body: const <String, Object>{});
    return AdminSool.fromJson(json as Map<String, dynamic>);
  }

  /// 체험하는 곳 찾기 — 숨긴 곳 포함, limit 개씩 (GET /admin/experiences?q=&status=&cursor=&limit=)
  Future<CursorPage<AdminExperience>> adminListExperiences(
    String password, {
    String q = '',
    String status = 'all',
    String? cursor,
    int limit = pageSize,
  }) async => CursorPage.fromJson(
    await _send('/admin/experiences', query: _listQuery(q, status, cursor, limit), headers: _admin(password))
        as Map<String, dynamic>,
    AdminExperience.fromJson,
  );

  /// 체험하는 곳 넣기(slug 없음, POST — slug 는 input 안에) · 고치기(PUT)
  Future<AdminExperience> adminSaveExperience(String password, Map<String, dynamic> input, {String? slug}) async =>
      AdminExperience.fromJson(
        await _send(
              slug == null ? '/admin/experiences' : '/admin/experiences/${Uri.encodeComponent(slug)}',
              headers: _admin(password),
              body: input,
              method: slug == null ? 'POST' : 'PUT',
            )
            as Map<String, dynamic>,
      );

  /// 체험하는 곳 숨기기(DELETE) · 되살리기(POST …/restore)
  Future<AdminExperience> adminSetExperienceHidden(String password, String slug, {required bool hidden}) async {
    final path = '/admin/experiences/${Uri.encodeComponent(slug)}';
    final json = hidden
        ? await _send(path, headers: _admin(password), method: 'DELETE')
        : await _send('$path/restore', headers: _admin(password), body: const <String, Object>{});
    return AdminExperience.fromJson(json as Map<String, dynamic>);
  }

  // ---- 공통 처리 ----

  /// 한국어는 서버의 기본값이라 붙이지 않습니다(주소가 예전과 같아 캐시 · 로그를 그대로 씀). 영어만 `lang=en`.
  Map<String, String> _langQuery(AppLang lang) => lang == AppLang.ko ? const {} : {'lang': lang.name};

  Future<dynamic> _get(String path, {Map<String, String>? query, Map<String, String> headers = const {}}) =>
      _send(path, query: query, headers: headers);

  /// [method] 를 안 주면 [body] 가 있을 때 POST(JSON), 없을 때 GET. 관리자 주소는 PUT · DELETE 도 씁니다.
  Future<dynamic> _send(
    String path, {
    Map<String, String>? query,
    Map<String, String> headers = const {},
    Object? body,
    String? method,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    final allHeaders = {'Accept': 'application/json', ...headers};

    final http.Response response;
    try {
      // AI 추천은 서버에서 12초까지 걸릴 수 있어 넉넉히 기다립니다.
      final jsonHeaders = {...allHeaders, 'Content-Type': 'application/json; charset=utf-8'};
      final bytes = body == null ? null : utf8.encode(jsonEncode(body));
      response = await switch (method ?? (body == null ? 'GET' : 'POST')) {
        'PUT' => _client.put(uri, headers: jsonHeaders, body: bytes),
        'DELETE' => _client.delete(uri, headers: allHeaders),
        'POST' => _client.post(uri, headers: jsonHeaders, body: bytes),
        _ => _client.get(uri, headers: allHeaders),
      }.timeout(const Duration(seconds: 30));
    } catch (_) {
      // 서버가 꺼져 있거나 주소가 틀린 경우. 앱이 죽지 않고 안내 문구를 보여 주게 합니다.
      throw const ApiException('서버에 연결할 수 없어요. 서버가 켜져 있는지 확인해 주세요.');
    }

    // 한글이 깨지지 않도록 바이트를 직접 UTF-8 로 풉니다.
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(text);
    }
    throw ApiException(_detailOf(text, response.statusCode), statusCode: response.statusCode);
  }

  /// 오류 본문 `{detail: "..."}` 에서 설명을 꺼냅니다. 모양이 다르면 기본 문구.
  String _detailOf(String text, int status) {
    try {
      final json = jsonDecode(text);
      if (json is Map && json['detail'] is String) return json['detail'] as String;
    } catch (_) {}
    if (status == 404) return '찾을 수 없어요.';
    return '서버 오류 ($status)';
  }

  void close() => _client.close();
}
