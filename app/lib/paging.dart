// 관리자 찾기 목록의 커서 기반 쪽 나누기(docs/api.md "쪽 나누기(커서)"). 웹 web/src/lib/paging.ts 와 같은 규칙입니다.
// 상태는 컨트롤러(AdminController · AdminExperiencesController)가 들고, 여기는 자료 모양과 순수 함수만.

/// 서버가 한 번에 주는 모양. nextCursor 는 뜻을 몰라도 되는 글이고, 마지막 쪽이면 null
class CursorPage<T> {
  const CursorPage(this.items, {required this.total, this.nextCursor});
  final List<T> items;
  final int total;
  final String? nextCursor;

  factory CursorPage.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) item) => CursorPage(
    [for (final e in json['items'] as List) item(e as Map<String, dynamic>)],
    total: json['total'] as int,
    nextCursor: json['next_cursor'] as String?,
  );
}

/// 한 번에 받을 수(서버 기본과 같음) · 서버가 받는 가장 큰 수
const pageSize = 20;
const pageMax = 100;

/// 다음 쪽을 뒤에 붙입니다. 이미 있는 줄(같은 열쇠)은 다시 넣지 않습니다.
List<T> appendPage<T>(List<T> prev, List<T> next, String Function(T) keyOf) {
  final seen = {for (final item in prev) keyOf(item)};
  return [...prev, ...next.where((item) => !seen.contains(keyOf(item)))];
}

/// 저장 · 숨기기 뒤 다시 불러올 때 몇 개를 받을지: 보고 있던 만큼(20~100). 그래야 "더 보기"로 연 줄이 닫히지 않습니다.
int reloadLimit(int loaded) => loaded.clamp(pageSize, pageMax);
