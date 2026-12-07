// 서버와 통하는 유일한 문: 화면과 컨트롤러는 http 를 직접 부르지 않고 여기 메서드만 씁니다.
// 새 서버 주소를 쓰려면 docs/api.md 를 먼저 고치고 이 파일에 메서드를 하나 더하세요.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../app_lang.dart';
import '../config.dart';
import '../models/sool.dart';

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
          body: {'messages': [for (final m in messages) m.toJson()]},
        )
        as Map<String, dynamic>,
  );

  // ---- 공통 처리 ----

  /// 한국어는 서버의 기본값이라 붙이지 않습니다(주소가 예전과 같아 캐시 · 로그를 그대로 씀). 영어만 `lang=en`.
  Map<String, String> _langQuery(AppLang lang) => lang == AppLang.ko ? const {} : {'lang': lang.name};

  Future<dynamic> _get(String path, {Map<String, String>? query, Map<String, String> headers = const {}}) =>
      _send(path, query: query, headers: headers);

  /// [body] 가 있으면 POST(JSON), 없으면 GET.
  Future<dynamic> _send(
    String path, {
    Map<String, String>? query,
    Map<String, String> headers = const {},
    Object? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    final allHeaders = {'Accept': 'application/json', ...headers};

    final http.Response response;
    try {
      // AI 추천은 서버에서 12초까지 걸릴 수 있어 넉넉히 기다립니다.
      response = await (body == null
              ? _client.get(uri, headers: allHeaders)
              : _client.post(
                  uri,
                  headers: {...allHeaders, 'Content-Type': 'application/json; charset=utf-8'},
                  body: utf8.encode(jsonEncode(body)),
                ))
          .timeout(const Duration(seconds: 30));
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
