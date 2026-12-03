// AI 음식 추천 횟수 · 내 API 키(순수 함수). 웹 web/src/lib/aiKey.ts 와 같은 규칙입니다.
// 규칙은 서버가 정합니다(docs/api.md "AI 사용 횟수"): 기기마다 무료 3번, 그 뒤에는 자기 키를 넣어야 AI 추천.
import 'dart:math';

import 'models/sool.dart';

/// 키를 만드는 곳(구글 AI Studio)
const aiKeyHelpUrl = 'https://aistudio.google.com/apikey';

/// 서버(services/ai_quota.py)와 같은 모양 검사. 틀린 모양은 저장하지 않습니다.
bool isApiKeyShape(String key) => RegExp(r'^[A-Za-z0-9_\-]{20,100}$').hasMatch(key.trim());

/// 서버가 받는 기기 번호 모양(영문 · 숫자 · - 8~64자)
bool isDeviceId(String? id) => id != null && RegExp(r'^[A-Za-z0-9\-]{8,64}$').hasMatch(id);

/// 새 기기 번호: 무작위 16바이트를 16진수 32자로. (uuid 패키지 없이 Dart 기본 Random.secure)
String makeDeviceId([Random? random]) {
  final r = random ?? Random.secure();
  return [for (var i = 0; i < 16; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
}

/// 화면에 보여 줄 키: 앞 4자와 뒤 4자만(어깨 너머로 보여도 괜찮게).
String maskKey(String key) => key.length <= 8 ? '••••' : '${key.substring(0, 4)}••••${key.substring(key.length - 4)}';

/// 결과 아래 안내의 종류. ownKey: 내 키로 AI 추천 · keyError: 내 키가 틀림 · free: 무료가 남음 · used: 다 씀 · limited: 오늘 IP 한도
enum QuotaState { ownKey, keyError, free, used, limited }

QuotaState quotaState(AiQuota quota) {
  if (quota.keyError) return QuotaState.keyError;
  if (quota.ownKey) return QuotaState.ownKey;
  if (quota.freeLeft <= 0) return QuotaState.used;
  if (quota.limited) return QuotaState.limited;
  return QuotaState.free;
}
