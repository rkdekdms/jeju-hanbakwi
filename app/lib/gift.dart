// 선물 고르기 입력(받는 사람 · 예산 · 취향)을 서버에 보낼 한 줄로 합치는 순수 함수(웹 lib/gift.ts 와 같음).
// 서버 규칙은 docs/api.md "GET /sools/gift".

/// 서버가 받는 글 길이(docs/api.md). 넘으면 422 라 앱에서 먼저 자릅니다.
const maxWishLength = 80;

String _squash(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

String _cut(String text) =>
    (text.length > maxWishLength ? text.substring(0, maxWishLength) : text)
        .trim();

/// 세 칸을 "부모님 환갑, 예산 5만 원대, 순한 걸로" 한 줄로 합칩니다. 빈 칸은 빼고, 80자까지.
/// 받는 사람([who])이 비었으면 "" — 화면은 이때 찾기를 하지 않습니다.
String composeWish(String who, String budget, String taste) {
  final w = _squash(who);
  if (w.isEmpty) return '';
  final b = _squash(budget);
  final t = _squash(taste);
  return _cut([w, if (b.isNotEmpty) '예산 $b', if (t.isNotEmpty) t].join(', '));
}

/// 이미 합쳐진 글을 서버에 보낼 모양으로(PairingController 의 normalize).
String normalizeWish(String input) => _cut(_squash(input));
