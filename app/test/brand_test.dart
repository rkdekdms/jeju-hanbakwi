// 한국어 · 영어 문구가 빠짐없이 채워져 있고, 서버에 보내는 값(취향 · 음식)은 두 언어가 같은지 확인합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/models/sool.dart';

import 'support.dart';

/// 한 언어의 모든 문구(인자가 있는 것은 예시 값을 넣어서). 새 문구를 더하면 여기에도 한 줄 더하세요.
Map<String, String> allTexts(Strings s) {
  final pick = SoolPick.fromJson({'sool': soolJson(), 'score': 1, 'by': 'ai', 'reason': '이유'});
  return {
    'name': s.name,
    'learningNotice': s.learningNotice,
    'eyebrow': s.eyebrow,
    'title': s.title,
    'lead': s.lead,
    'heroBreweries': s.heroBreweries(2),
    'heroSools': s.heroSools(3),
    'mapNav': s.mapNav,
    'mapNote': s.mapNote,
    'mapAll': s.mapAll,
    'mapSelected': s.mapSelected('A'),
    'mapOnlyThis': s.mapOnlyThis,
    'soolSameBrewery': s.soolSameBrewery,
    'searchClear': s.searchClear,
    'searchEmpty': s.searchEmpty('A'),
    'searchFound': s.searchFound(2),
    'searchPlaceholder': s.searchPlaceholder,
    'copiedAddress': s.copiedAddress,
    'copyAddress': s.copyAddress,
    'callPhone': s.callPhone('064'),
    'directionsLabel': s.directionsLabel,
    'directionsNaver': s.directionsNaver,
    'directionsKakao': s.directionsKakao,
    'directionsNaverA11y': s.directionsNaverA11y,
    'directionsKakaoA11y': s.directionsKakaoA11y,
    'mapZoomIn': s.mapZoomIn,
    'mapZoomOut': s.mapZoomOut,
    'allChip': s.allChip(3),
    'groupName': s.groupName('탁주'),
    'kindName': s.kindName('탁주(고도)'),
    'cityName': s.cityName('제주시'),
    'pinSummary': s.pinSummary(2, true),
    'pinLabel': s.pinLabel('A', 2),
    'sourceTitle': s.sourceTitle,
    'sourceLink': s.sourceLink('A'),
    'sourceDataLabel': s.sourceDataLabel,
    'sourceVersionLabel': s.sourceVersionLabel,
    'sourceLicenseLabel': s.sourceLicenseLabel,
    'sourceMapLabel': s.sourceMapLabel,
    'sourceMap': s.sourceMap,
    'sourcePhotoLabel': s.sourcePhotoLabel,
    'sourcePhoto': s.sourcePhoto,
    'productPhotoCredit': s.productPhotoCredit,
    'officialPhotoCredit': s.officialPhotoCredit('A'),
    'placePhotoCredit': s.placePhotoCredit('A', 'CC'),
    'productPhotoLabel': s.productPhotoLabel('A'),
    'pairingNav': s.pairingNav,
    'recommendTitle': s.recommendTitle,
    'recommendLead': s.recommendLead,
    'pairingTitle': s.pairingTitle,
    'pairingLead': s.pairingLead,
    'pairingPlaceholder': s.pairingPlaceholder,
    'pairingButton': s.pairingButton,
    'pairingIdle': s.pairingIdle,
    'pairingLoading': s.pairingLoading,
    'pairingEmpty': s.pairingEmpty('치킨'),
    'pairingResult': s.pairingResult('치킨', 2),
    'pairingNote': s.pairingNote,
    'pairingNoteAi': s.pairingNoteAi,
    'aiFreeLeft': s.aiFreeLeft(2, 3),
    'aiOwnKey': s.aiOwnKey,
    'aiUsed': s.aiUsed,
    'aiLimited': s.aiLimited,
    'aiKeyError': s.aiKeyError,
    'aiKeyTitle': s.aiKeyTitle,
    'aiKeyHelp': s.aiKeyHelp,
    'aiKeyHelpLink': s.aiKeyHelpLink,
    'aiKeyLabel': s.aiKeyLabel,
    'aiKeyPlaceholder': s.aiKeyPlaceholder,
    'aiKeySave': s.aiKeySave,
    'aiKeyBadShape': s.aiKeyBadShape,
    'aiKeySaved': s.aiKeySaved('AIza••••1234'),
    'aiKeyClear': s.aiKeyClear,
    'aiKeyPrivacy': s.aiKeyPrivacy,
    'pairingPick': s.pairingPick(pick),
    'tasteTitle': s.tasteTitle,
    'tasteLead': s.tasteLead,
    'cocktailTitle': s.cocktailTitle,
    'cocktailLead': s.cocktailLead,
    'cocktailNote': s.cocktailNote,
    'cocktailBase': s.cocktailBase,
    'cocktailTip': s.cocktailTip,
    'notesTitle': s.notesTitle,
    'notesLead': s.notesLead,
    'notesBadge': s.notesBadge,
    'notesEmpty': s.notesEmpty,
    'notesAdd': s.notesAdd,
    'notesSool': s.notesSool,
    'notesSoolPick': s.notesSoolPick,
    'notesName': s.notesName,
    'notesIngredients': s.notesIngredients,
    'notesIngredientsHint': s.notesIngredientsHint,
    'notesMemo': s.notesMemo,
    'notesRating': s.notesRating,
    'notesFromRecipe': s.notesFromRecipe,
    'notesSave': s.notesSave,
    'notesCancel': s.notesCancel,
    'notesEdit': s.notesEdit,
    'notesDelete': s.notesDelete,
    'notesDeleteConfirm': s.notesDeleteConfirm,
    'notesErrSool': s.notesErrSool,
    'notesErrName': s.notesErrName,
    'notesErrIngredients': s.notesErrIngredients,
    'notesErrFull': s.notesErrFull,
    'tasteButton': s.tasteButton,
    'tasteReset': s.tasteReset,
    'tasteNeedAll': s.tasteNeedAll,
    'tasteLoading': s.tasteLoading,
    'tasteEmpty': s.tasteEmpty,
    'tasteResult': s.tasteResult(1),
    'tasteNote': s.tasteNote,
    'tastePick': s.tastePick(['이유']),
    'visitTitle': s.visitTitle,
    'visitLead': s.visitLead,
    'visitCount': s.visitCount(5, 3),
    'visitChecked': s.visitChecked('2026-12-01'),
    'visitSource': s.visitSource,
    'visitNotice': s.visitNotice,
    'visitDuration': s.visitDuration,
    'visitPrice': s.visitPrice,
    'visitBooking': s.visitBooking,
    'visitContact': s.visitContact,
    'visitAddress': s.visitAddress,
    'visitPrograms': s.visitPrograms(3),
    'visitHomepage': s.visitHomepage,
    'visitInstagram': s.visitInstagram,
    'visitAmenities': s.visitAmenities,
    'visitFacilities': s.visitFacilities,
    'visitKids': s.visitKids,
    'visitSameDay': s.visitSameDay,
    'visitAccessible': s.visitAccessible,
    'visitLanguage': s.visitLanguage,
    'visitProgramsTitle': s.visitProgramsTitle,
    'soolNoIntro': s.soolNoIntro,
    'soolAwards': s.soolAwards,
    'awardsCount': s.awardsCount(1),
    'soolMore': s.soolMore,
    'detailIntro': s.detailIntro,
    'detailFeature': s.detailFeature,
    'detailAddress': s.detailAddress,
    'detailHomepage': s.detailHomepage,
    'shelfMore': s.shelfMore(9, 40),
    'sheetClose': s.sheetClose,
    'soolEmpty': s.soolEmpty,
    'soolLoading': s.soolLoading,
    'soolRetry': s.soolRetry,
    'errorMessage': s.errorMessage('서버 오류'),
    'cannotOpen': s.cannotOpen('https://example.com'),
    'favoriteChip': s.favoriteChip(1),
    'favoriteAdd': s.favoriteAdd('A'),
    'favoriteRemove': s.favoriteRemove('A'),
    'favoriteMark': s.favoriteMark,
    'favoriteEmpty': s.favoriteEmpty,
    'favoriteNote': s.favoriteNote,
    'ratingMine': s.ratingMine,
    'ratingLabel': s.ratingLabel('A'),
    'ratingStar': s.ratingStar(2),
    'ratingMark': s.ratingMark(4),
    'ratingChip': s.ratingChip(3),
    'ratingEmpty': s.ratingEmpty,
    'ratingNote': s.ratingNote,
    'ageQuestion': s.ageQuestion,
    'ageBody': s.ageBody,
    'ageYes': s.ageYes,
    'ageNo': s.ageNo,
    'ageDeclinedTitle': s.ageDeclinedTitle,
    'ageDeclinedBody': s.ageDeclinedBody,
    'ageRetry': s.ageRetry,
    'footerCompany': s.footerCompany,
    'footerAbout': s.footerAbout,
    'footerPlace': s.footerPlace,
    'footerTrade': s.footerTrade,
    'footerCeo': s.footerCeo,
    'footerCopyright': s.footerCopyright,
    'aboutOpen': s.aboutOpen,
    'drinkWarning': s.drinkWarning,
  };
}

/// 문구에 한글이 들어 있는지(영어 화면에 한국어가 새어 나오지 않는지 볼 때 씀)
final hangul = RegExp(r'[가-힣]');

void main() {
  test('Strings.of: 언어에 맞는 문구 묶음을 돌려준다', () {
    expect(Strings.of(AppLang.ko).lang, AppLang.ko);
    expect(Strings.of(AppLang.en).lang, AppLang.en);
  });

  test('두 언어 모두 모든 문구가 비어 있지 않다', () {
    for (final s in [Strings.ko, Strings.en]) {
      allTexts(s).forEach((key, text) => expect(text.trim(), isNotEmpty, reason: '${s.lang.name}.$key'));
      expect(s.tasteQuestions, isNotEmpty);
      expect(s.pairingExamples, isNotEmpty);
    }
  });

  test('영어 문구에는 한글이 없다(서비스 이름 · 음식 예시 입력 안내 · 데이터 이름은 예외)', () {
    const allowed = {'name', 'pairingPlaceholder', 'sourceLink'};
    allTexts(Strings.en).forEach((key, text) {
      if (allowed.contains(key)) return;
      expect(text, isNot(contains(hangul)), reason: key);
    });
  });

  test('서비스 이름은 두 언어 모두 탐라아라길', () {
    expect(Strings.ko.name, '탐라아라길');
    expect(Strings.en.name, '탐라아라길');
  });

  test('취향 질문: 서버에 보내는 key · value 는 두 언어가 같고, 보이는 글만 다르다', () {
    List<String> values(Strings s) => [
      for (final q in s.tasteQuestions) ...[q.key, for (final o in q.options) o.value],
    ];
    expect(values(Strings.en), values(Strings.ko));
    expect(Strings.en.tasteQuestions.first.question, isNot(Strings.ko.tasteQuestions.first.question));
  });

  test('음식 예시: 서버에는 같은 한국어 음식 이름을 보내고, 영어는 영어 이름을 보여 준다', () {
    expect(
      [for (final f in Strings.en.pairingExamples) f.value],
      [for (final f in Strings.ko.pairingExamples) f.value],
    );
    expect(Strings.en.pairingExamples.first.label, 'Pork belly');
    expect(Strings.en.pairingResult('치킨', 2), "2 liquors for 'Fried chicken'");
  });

  test('갈래 · 주종 · 도시 이름: 영어로 바꾸고, 모르는 값은 그대로', () {
    expect(Strings.en.groupName('증류주'), 'Distilled');
    expect(Strings.en.kindName('탁주(저도)'), 'Takju (lower ABV)');
    expect(Strings.ko.groupName('탁주'), '막걸리'); // 칩은 익숙한 이름
    expect(Strings.ko.groupName('증류주'), '소주·증류주');
    expect(Strings.en.kindName('약주'), 'Yakju');
    expect(Strings.en.kindName('기타주'), '기타주');
    expect(Strings.en.cityName('서귀포시'), 'Seogwipo City');
    expect(Strings.en.cityName('제주시'), 'Jeju City');
  });

  test('추천 이유: 한국어는 서버 이유 그대로, 영어는 한국어 이유 대신 짧은 꼬리표', () {
    final ai = SoolPick.fromJson({'sool': soolJson(), 'score': 3, 'by': 'ai', 'reason': '산뜻해요'});
    final rule = SoolPick.fromJson({'sool': soolJson(), 'score': 2, 'by': 'rule', 'reason': '직접 언급: 치킨'});
    expect(Strings.ko.pairingPick(ai), 'AI 추천 · 산뜻해요');
    expect(Strings.ko.pairingPick(rule), '직접 언급: 치킨');
    expect(Strings.en.pairingPick(ai), 'AI pick');
    expect(Strings.en.pairingPick(rule), isNot(contains(hangul)));
    expect(Strings.en.tastePick(['도수 25도']), isNot(contains(hangul)));
  });

  test('영어 숫자 글: 1 이면 단수', () {
    expect(Strings.en.heroBreweries(1), '1 brewery');
    expect(Strings.en.heroSools(3), '3 traditional liquors');
  });

  test('바닥글: 회사 이름 · 대표 · 음주 경고가 두 언어에 있다', () {
    expect(Strings.ko.footerCompany, '탐라아라길 양조장');
    expect(Strings.en.footerCompany, 'Tamra Aragil Brewery');
    expect(Strings.ko.drinkWarning, startsWith('경고:'));
    expect(Strings.en.drinkWarning, startsWith('Warning:'));
    expect(Strings.ko.footerCeo, '대표 장미현');
    expect(Strings.en.footerCeo, contains('Jang Mi-hyeon'));
  });
}
