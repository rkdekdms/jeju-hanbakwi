// 추천 탭 "홈 칵테일"의 조합 놀이: 술 1 + 섞을 것 1 + 마무리 1 을 고르면 잔 색이 바뀌고 결과가 나옵니다.
// AI 없이 정해 둔 표로만 계산합니다(지어낸 배합은 비율이 틀리거나 독할 수 있어 쓰지 않음).
// 정답 조합은 cocktails.dart 의 6가지 레시피뿐이고, 선택지도 그 레시피 재료에서 뽑은 고정 목록입니다.
// 웹 web/src/lib/cocktailMix.ts 와 같은 내용입니다. 한쪽을 고치면 다른 쪽도 고칩니다.

import 'cocktails.dart';

enum Mixer { tonic, soda, juice, milk }

enum Finish { lemon, tangerine, grenadine, honey, ice }

/// 잔 그림에 칠하는 색 이름. 실제 값은 theme.dart 의 AppColors.drink* 한 곳에만 둡니다.
enum DrinkColor { clear, citrus, milk, coffee, sunset }

/// 레시피마다 정답 조합(바탕 술 id → 섞을 것 · 마무리). cocktails.dart 재료와 같아야 합니다(테스트로 확인).
const recipeMix = <String, (Mixer, Finish)>{
  'jeju-030': (Mixer.tonic, Finish.lemon), // 고소리 토닉
  'jeju-007': (Mixer.soda, Finish.tangerine), // 감귤 하이볼
  'jeju-008': (Mixer.soda, Finish.tangerine), // 혼디 스프리츠
  'jeju-002': (Mixer.juice, Finish.grenadine), // 귀감 선라이즈
  'jeju-012': (Mixer.milk, Finish.ice), // 몬순 커피 밀크
  'jeju-009': (Mixer.milk, Finish.honey), // 연하 막걸리 라떼
};

/// 술만 부었을 때의 색(투명한 소주 · 귤빛 술 · 커피술 · 뽀얀 막걸리)
const _baseColor = <String, DrinkColor>{
  'jeju-030': DrinkColor.clear,
  'jeju-007': DrinkColor.citrus,
  'jeju-008': DrinkColor.citrus,
  'jeju-002': DrinkColor.citrus,
  'jeju-012': DrinkColor.coffee,
  'jeju-009': DrinkColor.milk,
};

const _mixerColor = <Mixer, DrinkColor>{
  Mixer.tonic: DrinkColor.clear,
  Mixer.soda: DrinkColor.clear,
  Mixer.juice: DrinkColor.citrus,
  Mixer.milk: DrinkColor.milk,
};

/// 지금까지 고른 것. 같은 것을 다시 누르면 빠집니다(toggle*).
class MixPick {
  const MixPick({this.soolId, this.mixer, this.finish});
  final String? soolId;
  final Mixer? mixer;
  final Finish? finish;

  bool get isComplete => soolId != null && mixer != null && finish != null;

  MixPick toggleSool(String id) => MixPick(soolId: soolId == id ? null : id, mixer: mixer, finish: finish);
  MixPick toggleMixer(Mixer m) => MixPick(soolId: soolId, mixer: mixer == m ? null : m, finish: finish);
  MixPick toggleFinish(Finish f) => MixPick(soolId: soolId, mixer: mixer, finish: finish == f ? null : f);
}

/// 잔 모습: 위 액체 색 · 아래로 가라앉은 층 색 · 잔 위 장식 · 채운 높이(0~1).
/// 아무것도 안 골랐으면 빈 잔(liquid null, level 0). 술만 부으면 반쯤, 섞을 것까지 부으면 거의 가득.
class GlassLook {
  const GlassLook({this.liquid, this.bottom, this.garnish, this.level = 0});
  final DrinkColor? liquid;
  final DrinkColor? bottom;
  final Finish? garnish;
  final double level;
}

GlassLook glassLook(MixPick pick) {
  final base = pick.soolId == null ? null : (_baseColor[pick.soolId] ?? DrinkColor.clear);
  var liquid = base;
  DrinkColor? bottom;
  if (pick.mixer != null && base != null) {
    final mixer = _mixerColor[pick.mixer]!;
    // 투명한 탄산을 부으면 술 색이 옅게 남고, 색 있는 것을 부으면 그 색이 됩니다.
    liquid = mixer == DrinkColor.clear ? base : mixer;
    // 진한 술(커피술) 위에 우유를 부으면 두 층으로 나뉩니다(몬순 커피 밀크).
    if (base == DrinkColor.coffee && mixer != DrinkColor.clear) bottom = DrinkColor.coffee;
  }
  // 석류 시럽은 무거워 아래로 가라앉아 노을빛 층이 됩니다(귀감 선라이즈).
  if (pick.finish == Finish.grenadine && liquid != null) bottom = DrinkColor.sunset;
  final level = liquid == null ? 0.0 : (pick.mixer != null ? 0.8 : 0.4);
  return GlassLook(liquid: liquid, bottom: bottom, garnish: pick.finish, level: level);
}

/// 결과: 맞는 레시피면 matched true, 없는 조합이면 고른 술에 가장 가까운 레시피(matched false).
class MixResult {
  const MixResult(this.matched, this.cocktail);
  final bool matched;
  final Cocktail cocktail;
}

/// 다 안 골랐으면 null.
MixResult? mixResult(MixPick pick, List<Cocktail> items) {
  if (!pick.isComplete || items.isEmpty) return null;
  // 같은 술 3점 · 같은 섞을 것 1점 · 같은 마무리 1점. 술이 가장 중요해서 고른 술의 레시피가 늘 이깁니다.
  int score(Cocktail c) {
    final mix = recipeMix[c.soolId];
    if (mix == null) return -1;
    return (c.soolId == pick.soolId ? 3 : 0) + (mix.$1 == pick.mixer ? 1 : 0) + (mix.$2 == pick.finish ? 1 : 0);
  }

  var best = items.first;
  for (final c in items) {
    if (score(c) > score(best)) best = c;
  }
  return MixResult(score(best) == 5, best);
}
