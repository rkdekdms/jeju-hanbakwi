// 추천 탭 아래 "제주 술로 만드는 홈 칵테일"의 임시 데이터. 웹 web/src/lib/cocktails.ts 와 같은 내용입니다.
// 우리 목록(공공데이터 전통주 40가지)에 있는 제주 술 하나에 집에 흔한 재료만 더하는 간단한 배합이고,
// 양조장 공식 레시피가 아니라 널리 알려진 칵테일 모양에 제주 술을 넣은 학습용 배합이라 화면에도 그렇게 적습니다.
// 분량은 잔에 붓는 비율(예: 1 : 3)입니다. 서버로 옮기기 전까지는 웹과 앱 두 곳을 함께 고쳐야 합니다.

import 'app_lang.dart';
import 'cocktails_en.dart';

class Cocktail {
  const Cocktail({
    required this.name,
    required this.style,
    required this.soolId,
    required this.soolName,
    required this.ingredients,
    required this.method,
    required this.tip,
  });
  final String name;
  final String style; // 어떤 칵테일 모양을 따랐는지(영문)
  final String soolId; // 바탕 술 id(목록의 jeju-0NN). 사진도 이 id 로 찾습니다
  final String soolName; // 바탕 술 이름 · 양조장
  final List<String> ingredients; // 재료와 비율
  final String method;
  final String tip;
}

const cocktails = [
  Cocktail(
    name: '고소리 토닉',
    style: 'Gin & Tonic',
    soolId: 'jeju-030',
    soolName: '고소리술 · 제주샘주',
    ingredients: ['고소리술 1', '토닉워터 3', '얼음', '레몬 슬라이스'],
    method: '얼음을 채운 잔에 고소리술을 붓고, 토닉워터를 천천히 부은 뒤 레몬을 올립니다.',
    tip: '레몬 대신 귤 껍질을 비틀어 넣으면 제주 향이 납니다.',
  ),
  Cocktail(
    name: '감귤 하이볼',
    style: 'Highball',
    soolId: 'jeju-007',
    soolName: '제주 감귤주 · 시트러스',
    ingredients: ['제주 감귤주 1', '탄산수 4', '얼음', '귤 슬라이스'],
    method: '얼음 잔에 감귤주를 붓고 탄산수를 채운 뒤 한 번만 가볍게 젓습니다.',
    tip: '50도라 탄산수를 넉넉히 넣습니다. 진저에일로 바꿔도 됩니다.',
  ),
  Cocktail(
    name: '혼디 스프리츠',
    style: 'Spritz',
    soolId: 'jeju-008',
    soolName: '혼디주 · 시트러스',
    ingredients: ['혼디주 2', '탄산수 1', '얼음', '귤 한 조각'],
    method: '와인잔에 얼음을 넣고 혼디주와 탄산수를 차례로 부은 뒤 귤을 띄웁니다.',
    tip: '술과 잔을 미리 차갑게 해 두면 탄산이 오래갑니다.',
  ),
  Cocktail(
    name: '귀감 선라이즈',
    style: 'Tequila Sunrise',
    soolId: 'jeju-002',
    soolName: '귀감 · 시트러스',
    ingredients: ['귀감 1', '감귤 주스 2', '석류 시럽(그레나딘) 0.5', '얼음'],
    method: '얼음 잔에 귀감 → 감귤 주스 순으로 붓고, 시럽을 마지막에 넣으면 아래로 가라앉아 노을빛이 됩니다.',
    tip: '젓지 않아야 두 가지 색이 남습니다.',
  ),
  Cocktail(
    name: '드랍더비트 밀크',
    style: 'Kahlua Milk',
    soolId: 'jeju-036',
    soolName: '드랍더비트 · 제주왕지케',
    ingredients: ['드랍더비트 1', '우유 3', '얼음'],
    method: '얼음 잔에 드랍더비트를 붓고 우유를 천천히 부어 붉은빛 · 흰빛 두 층을 만듭니다.',
    tip: '살살 저으면 연분홍빛으로 섞입니다. 우유 대신 두유로 바꿔도 됩니다.',
  ),
  Cocktail(
    name: '연하 막걸리 라떼',
    style: 'Makgeolli Latte',
    soolId: 'jeju-009',
    soolName: '연하 · 이시보 양조장',
    ingredients: ['연하 1', '우유 1', '꿀 1작은술', '얼음'],
    method: '연하를 살살 흔들어 섞은 뒤, 우유 · 꿀과 함께 잔에 붓고 젓습니다.',
    tip: '탁주라 가라앉아 있으니 병을 거꾸로 한 번 뒤집어 섞어 씁니다.',
  ),
];

/// 지금 화면 언어의 칵테일 목록(영어는 cocktails_en.dart).
List<Cocktail> cocktailsOf(AppLang lang) => lang == AppLang.en ? cocktailsEn : cocktails;

/// 칵테일 카드의 바탕 술 사진: 병만 크게 보이도록 다듬은 누끼(웹 /images/cocktails/, git 제외).
/// 웹에 그 파일이 없으면(배포 전) 목록과 같은 상품 사진 [cocktailFallbackPhoto] 를 씁니다.
String cocktailPhoto(Cocktail c) => '/images/cocktails/${c.soolId}.png';

String cocktailFallbackPhoto(Cocktail c) => '/images/products/${c.soolId}.png';
