// 술 목록을 거르고 묶고 글로 바꾸는 순수 함수들. 화면 없이 test/sool_utils_test.dart 에서 시험합니다.
// 웹 web/src/lib/sool.ts 의 계산 함수와 같은 일을 합니다. 한쪽을 고치면 다른 쪽도 맞춰 주세요.

import 'models/sool.dart';

/// 칩에 쓰는 큰 갈래. 원본 주종 "탁주(고도)"·"탁주(저도)"는 둘 다 "탁주"로 묶습니다.
const soolGroups = ['탁주', '약주', '증류주', '과실주', '리큐르'];

/// 원본 주종을 큰 갈래로 바꿉니다. 모르는 주종은 null.
String? groupOf(String kind) {
  for (final g in soolGroups) {
    if (kind.startsWith(g)) return g;
  }
  return null;
}

/// 갈래로 거릅니다. 고르지 않으면(null) 전부 돌려줍니다.
List<Sool> filterByGroup(List<Sool> sools, String? group) =>
    group == null ? sools : sools.where((s) => groupOf(s.kind) == group).toList();

/// 도수와 용량을 한 줄로. 없는 값은 빼고, 둘 다 없으면 빈 글. 예: "40도 · 500ml"
String formatSpec(num? abv, int? volumeMl) {
  final parts = <String>[if (abv != null) '${_plain(abv)}도', if (volumeMl != null) '${volumeMl}ml'];
  return parts.join(' · ');
}

/// 25.0 → "25", 6.5 → "6.5" (서버가 정수를 소수로 보내도 웹과 같은 글이 나오게)
String _plain(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';

/// 주소에서 "제주시" / "서귀포시"를 찾아 돌려줍니다. 원본 주소 쓰는 법이 제각각이라 글자만 봅니다.
String cityOf(String address) {
  if (address.contains('서귀포')) return '서귀포시';
  if (address.contains('제주시')) return '제주시';
  return '';
}

/// 양조장 이름에서 회사 형태(농업회사법인 · 주식회사 · (주) …)를 떼어 짧게 보여 줍니다.
String shortBreweryName(String name) {
  final short = name.replaceAll(RegExp(r'농업회사법인|주식회사|\(주\)|㈜'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
  return short.isEmpty ? name : short;
}

/// 지도 핀 하나 = 같은 좌표의 양조장 하나. 그 양조장의 술을 함께 담습니다.
class BreweryPin {
  BreweryPin({
    required this.key,
    required this.name,
    required this.lat,
    required this.lng,
    required this.precision,
    required this.address,
    required this.sools,
  });
  final String key;
  String name;
  final double lat;
  final double lng;
  final String precision; // 건물 · 도로 · 동네
  final String address;
  final List<Sool> sools;
}

/// 술 목록을 양조장(같은 좌표)별로 묶습니다. 좌표가 없는 술은 지도에 그릴 수 없어 뺍니다.
/// 이름은 묶인 술들의 양조장 이름 중 가장 짧은 것을 씁니다(같은 곳을 "시트러스" · "㈜시트러스" 처럼 다르게 적은 원본이 있어서).
List<BreweryPin> breweriesOf(List<Sool> sools) {
  final pins = <String, BreweryPin>{}; // Dart 의 Map 은 넣은 순서를 지킵니다
  for (final s in sools) {
    final lat = s.lat, lng = s.lng;
    if (lat == null || lng == null) continue;
    final key = '${lat.toStringAsFixed(5)},${lng.toStringAsFixed(5)}';
    final name = shortBreweryName(s.brewery);
    final pin = pins[key];
    if (pin != null) {
      pin.sools.add(s);
      if (name.length < pin.name.length) pin.name = name;
    } else {
      pins[key] = BreweryPin(
        key: key,
        name: name,
        lat: lat,
        lng: lng,
        precision: s.locationPrecision,
        address: s.address,
        sools: [s],
      );
    }
  }
  return pins.values.toList();
}

/// 핀 하나로 거릅니다. 고르지 않으면(null) 전부.
List<Sool> filterByBrewery(List<Sool> sools, BreweryPin? pin) {
  if (pin == null) return sools;
  final ids = {for (final s in pin.sools) s.id};
  return sools.where((s) => ids.contains(s.id)).toList();
}

/// 휴대폰 진열장(3열)에서 처음 보여 줄 술 수와 "더 보기" 한 번에 늘릴 수. 3의 배수라 줄이 딱 맞습니다.
const shelfStep = 9;

/// 넓은 화면(큰 카드 2~3열)에서 처음 보여 줄 수와 한 번에 늘릴 수.
const gridStep = 6;

/// "더 보기"를 눌렀을 때 보여 줄 수. 전체 수를 넘지 않습니다.
int nextShelfCount(int current, int total, {int step = shelfStep}) => current + step < total ? current + step : total;

/// 서버가 받는 음식 이름 길이(docs/api.md). 넘으면 서버가 422 를 돌려주므로 앱에서 먼저 자릅니다.
const maxFoodLength = 30;

/// 입력한 음식 이름을 서버에 보낼 모양으로 다듬습니다. 앞뒤 빈칸을 지우고, 가운데 여러 빈칸은 하나로, 30자까지.
/// 빈 값이면 "" — 화면은 이때 찾기를 하지 않습니다.
String normalizeFood(String input) {
  final one = input.trim().replaceAll(RegExp(r'\s+'), ' ');
  return (one.length > maxFoodLength ? one.substring(0, maxFoodLength) : one).trim();
}

/// 카드에 붙일 이유 글. AI 가 고른 술은 앞에 "AI 추천"을 붙여 사람이 쓴 글과 구별합니다.
String pickNote(SoolPick pick) => pick.byAi ? 'AI 추천 · ${pick.reason}' : pick.reason;

/// 고르는 중인 답(아직 안 고른 질문은 없음). 세 개를 다 골랐을 때만 완성된 답을 돌려줍니다.
TasteAnswers? completeAnswers(Map<String, String> picked) {
  final strength = picked['strength'], taste = picked['taste'], scent = picked['scent'];
  if (strength == null || taste == null || scent == null) return null;
  return TasteAnswers(strength: strength, taste: taste, scent: scent);
}

/// 갈래별 사진. 상품 사진이 아니라 그 갈래를 보여 주는 무료 사진입니다(위키미디어 공용, 웹 public/images/sool/).
class GroupPhoto {
  const GroupPhoto(this.src, this.alt, this.credit, this.license, this.page);
  final String src; // 웹이 가진 경로
  final String alt;
  final String credit;
  final String license;
  final String page;
}

const groupPhotos = {
  '탁주': GroupPhoto(
    '/images/sool/takju.jpg',
    '나무 탁자 위 잔에 담긴 뽀얀 막걸리',
    'jinho kim',
    'CC0',
    'https://commons.wikimedia.org/wiki/File:Makgeolli_4.jpg',
  ),
  '약주': GroupPhoto(
    '/images/sool/yakju.jpg',
    '뚜껑을 덮은 커다란 옹기 항아리 두 개',
    '14GTR',
    'CC0',
    'https://commons.wikimedia.org/wiki/File:Onggi_jars_from_Korea,_British_Museum_01.jpg',
  ),
  '증류주': GroupPhoto(
    '/images/sool/soju.jpg',
    '어두운 바탕에 줄지어 선 작은 유리 술잔',
    '작자 미상',
    '퍼블릭 도메인',
    'https://commons.wikimedia.org/wiki/File:Kieliszki_Z%C4%85bkowice_1920_Model_1089_shot_glasses.jpg',
  ),
  '과실주': GroupPhoto(
    '/images/sool/fruit.jpg',
    '그릇에 담긴 귤',
    'Daderot',
    'CC0',
    'https://commons.wikimedia.org/wiki/File:Tangerines_-_Massachusetts_-_DSC02904.jpg',
  ),
  '리큐르': GroupPhoto(
    '/images/sool/liqueur.jpg',
    '빗방울이 맺힌 붉은 동백꽃',
    'Lucas Libre',
    'CC BY 4.0',
    'https://commons.wikimedia.org/wiki/File:Camellia_japonica_flower_with_raindrops_in_the_sun.jpg',
  ),
};

/// 술 하나에 맞는 갈래 사진. 갈래를 모르면 약주(항아리) 사진을 씁니다.
GroupPhoto photoOf(Sool sool) => groupPhotos[groupOf(sool.kind) ?? '약주']!;

/// 웹이 가진 사진 경로("/images/…")를 앱에서 받을 수 있는 완성된 주소로 바꿉니다.
/// 이미 http 로 시작하면 그대로, 비었으면 null.
String? webAssetUrl(String? path, String webUrl) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http://') || path.startsWith('https://')) return path;
  return '$webUrl${path.startsWith('/') ? '' : '/'}$path';
}
