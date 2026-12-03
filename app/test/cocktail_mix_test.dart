// web/src/lib/cocktailMix.test.ts 와 같은 약속을 앱에서 확인합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/cocktail_mix.dart';
import 'package:jeju_hanbakwi/cocktails.dart';
import 'package:jeju_hanbakwi/cocktails_en.dart';

void main() {
  // 레시피 재료 글에 꼭 들어 있어야 하는 낱말(정답 표가 레시피와 어긋나지 않았는지 보려고)
  const mixerWord = {Mixer.tonic: '토닉', Mixer.soda: '탄산수', Mixer.juice: '주스', Mixer.milk: '우유'};
  const finishWord = {
    Finish.lemon: '레몬',
    Finish.tangerine: '귤',
    Finish.grenadine: '석류',
    Finish.honey: '꿀',
    Finish.ice: '얼음',
  };

  test('6가지 레시피마다 정답 조합이 있고, 재료 글과 맞는다', () {
    expect(recipeMix.keys.toSet(), cocktails.map((c) => c.soolId).toSet());
    for (final c in cocktails) {
      final (mixer, finish) = recipeMix[c.soolId]!;
      final rest = c.ingredients.skip(1).join(' '); // 첫 재료는 바탕 술
      expect(rest, contains(mixerWord[mixer]), reason: c.name);
      expect(rest, contains(finishWord[finish]), reason: c.name);
    }
  });

  test('다 고르지 않으면 결과 없음, 같은 칩을 다시 누르면 빠진다', () {
    expect(mixResult(const MixPick(), cocktails), isNull);
    final pick = const MixPick().toggleSool('jeju-030').toggleMixer(Mixer.tonic);
    expect(mixResult(pick, cocktails), isNull);
    expect(pick.toggleMixer(Mixer.tonic).mixer, isNull);
    expect(pick.toggleFinish(Finish.lemon).isComplete, isTrue);
  });

  test('6가지 정답 조합은 모두 그 레시피 완성', () {
    for (final c in cocktails) {
      final (mixer, finish) = recipeMix[c.soolId]!;
      final r = mixResult(MixPick(soolId: c.soolId, mixer: mixer, finish: finish), cocktails)!;
      expect(r.matched, isTrue, reason: c.name);
      expect(r.cocktail, same(c));
    }
  });

  test('없는 조합이면 고른 술의 레시피를 가깝다고 안내, 영어 목록이면 영어 레시피', () {
    // 고소리술 + 우유 + 꿀: 섞을 것 · 마무리는 연하 라떼와 같지만 술이 더 중요해 고소리 토닉
    final r = mixResult(const MixPick(soolId: 'jeju-030', mixer: Mixer.milk, finish: Finish.honey), cocktails)!;
    expect(r.matched, isFalse);
    expect(r.cocktail.name, '고소리 토닉');
    final en = mixResult(const MixPick(soolId: 'jeju-012', mixer: Mixer.milk, finish: Finish.ice), cocktailsEn)!;
    expect(en.cocktail.name, 'Monsoon Coffee Milk');
  });

  test('잔: 빈 잔 → 술만 반 잔 → 섞으면 거의 가득, 커피술 + 우유는 두 층, 석류 시럽은 노을빛 층', () {
    final empty = glassLook(const MixPick());
    expect((empty.liquid, empty.level), (null, 0.0));
    final half = glassLook(const MixPick(soolId: 'jeju-007'));
    expect((half.liquid, half.level), (DrinkColor.citrus, 0.4));
    final soda = glassLook(const MixPick(soolId: 'jeju-007', mixer: Mixer.soda));
    expect((soda.liquid, soda.level), (DrinkColor.citrus, 0.8));
    final latte = glassLook(const MixPick(soolId: 'jeju-012', mixer: Mixer.milk, finish: Finish.ice));
    expect((latte.liquid, latte.bottom, latte.garnish), (DrinkColor.milk, DrinkColor.coffee, Finish.ice));
    final sunrise = glassLook(const MixPick(soolId: 'jeju-002', mixer: Mixer.juice, finish: Finish.grenadine));
    expect(sunrise.bottom, DrinkColor.sunset);
  });

  test('술 없이 섞을 것 · 마무리만 고르면 장식만 있고 잔은 비어 있다', () {
    final look = glassLook(const MixPick(mixer: Mixer.milk, finish: Finish.grenadine));
    expect((look.liquid, look.bottom, look.garnish, look.level), (null, null, Finish.grenadine, 0.0));
  });
}
