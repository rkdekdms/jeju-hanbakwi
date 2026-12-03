// 내 별점 계산(순수 함수). 저장은 controllers/ratings_controller.dart 가 기기 저장소에 합니다.
// 모든 사람의 평균이 아니라 각자 기록용입니다. 로그인이 없어 한 사람이 여러 번 매길 수 있고,
// 쓰는 사람이 적으면 평균이 믿기 어려워서입니다(사용자와 정함). 웹 web/src/lib/ratings.ts 와 같은 규칙입니다.
import 'dart:convert';

import 'models/sool.dart';

bool _valid(Object? n) => n is int && n >= 1 && n <= 5;

/// 저장된 글을 별점 표(술 id → 1~5)로. 비었거나 깨진 값 · 1~5 가 아닌 값은 버립니다(앱은 계속 동작).
Map<String, int> parseRatings(String? raw) {
  if (raw == null || raw.isEmpty) return {};
  try {
    final value = jsonDecode(raw);
    if (value is! Map) return {};
    return {
      for (final e in value.entries)
        if (e.key is String && _valid(e.value)) e.key as String: e.value as int,
    };
  } on FormatException {
    return {};
  }
}

String encodeRatings(Map<String, int> ratings) => jsonEncode(ratings);

/// 별점을 매긴 새 표. 같은 별을 다시 누르면(또는 0) 별점을 지웁니다.
Map<String, int> rate(Map<String, int> ratings, String id, int stars) {
  final next = {...ratings};
  if (stars == ratings[id] || !_valid(stars)) {
    next.remove(id);
  } else {
    next[id] = stars;
  }
  return next;
}

/// 별점을 매긴 술만, 내 별점 높은 순으로(같은 별점은 원래 목록 순서 — Dart 의 sort 는 안정 정렬이 아니라 순번을 함께 봅니다).
List<Sool> sortByMyRating(List<Sool> sools, Map<String, int> ratings) {
  final rated = [
    for (var i = 0; i < sools.length; i++)
      if (ratings.containsKey(sools[i].id)) (i, sools[i]),
  ];
  rated.sort((a, b) {
    final byStars = ratings[b.$2.id]!.compareTo(ratings[a.$2.id]!);
    return byStars != 0 ? byStars : a.$1.compareTo(b.$1);
  });
  return [for (final r in rated) r.$2];
}
