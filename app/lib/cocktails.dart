// 경험하기 탭 아래 "제주 술 칵테일 레시피"의 임시 데이터. 웹 web/src/lib/cocktails.ts 와 같은 내용입니다.
// 바텐더 · 호텔이 언론에 공개한 배합만 옮깁니다. 분량은 원문 숫자 그대로, 순서는 우리 말로 다시 쓰고 원문 링크를 꼭 보여 줍니다.
// 과제 조건 때문에 문구는 술을 권하지 않고 재료 · 사람 · 과정을 설명하는 말로만 씁니다.
// 서버로 옮기기 전까지는 웹과 앱 두 곳을 함께 고쳐야 합니다.

import 'app_lang.dart';

class CocktailSource {
  const CocktailSource({required this.outlet, required this.date, required this.url});
  final String outlet; // 실린 곳
  final String date; // 실린 날
  final String url; // 원문 주소
}

class Cocktail {
  const Cocktail({
    required this.name,
    required this.base,
    required this.by,
    required this.ingredients,
    required this.steps,
    required this.glass,
    required this.note,
    required this.source,
  });
  final String name;
  final String base; // 바탕이 되는 제주 술
  final String by; // 만든 사람 · 곳
  final List<(String name, String amount)> ingredients; // 분량은 원문 그대로
  final List<String> steps; // 만드는 순서(우리 말로 다시 씀)
  final String glass; // 원문에 없으면 ''
  final String note; // 원문과 다르게 읽힐 수 있는 점. 없으면 ''
  final CocktailSource source;
}

/// 원문을 확인한 날
const cocktailsChecked = '2026-12-03';

const _gq = CocktailSource(outlet: 'GQ Korea', date: '2023-01-25', url: 'https://www.gqkorea.co.kr/?p=210509');
const _khan = CocktailSource(outlet: '경향신문', date: '2022-02-24', url: 'https://www.khan.co.kr/article/202202241401001');
const _khanEn = CocktailSource(
  outlet: 'Kyunghyang Shinmun',
  date: '2022-02-24',
  url: 'https://www.khan.co.kr/article/202202241401001',
);

const _khanNote = "기사 본문은 '한라산 소주 칵테일'로 소개하지만 배합표에는 허벅술로 적혀 있어 배합표를 따랐습니다.";
const _khanNoteEn =
    "The article calls these 'Hallasan soju cocktails', but its recipe lists Heobeok-sul, so we followed the recipe.";

const cocktails = <Cocktail>[
  Cocktail(
    name: '고소리술 네그로니 하이볼',
    base: '고소리술',
    by: 'BAR ZEST 김도형 바텐더',
    ingredients: [('고소리술', '20ml'), ('캄파리', '20ml'), ('스위트 버무스', '20ml'), ('토닉 워터', '60ml'), ('천혜향 주스', '60ml')],
    steps: ['롱 글라스에 얼음을 가득 채웁니다.', '고소리술 · 캄파리 · 스위트 버무스를 붓습니다.', '토닉 워터를 더합니다.', '천혜향 주스를 맨 위에 살며시 얹어 층을 냅니다.'],
    glass: '롱 글라스',
    note: '원문에는 칵테일 이름이 따로 없어, 원문의 설명(고소리술 네그로니에 탄산을 더한 하이볼)을 따라 이름을 붙였습니다.',
    source: _gq,
  ),
  Cocktail(
    name: '제주 슬링',
    base: '허벅술',
    by: '그랜드 하얏트 제주',
    ingredients: [
      ('허벅술', '90ml'),
      ('드라이 진', '10~15ml'),
      ('쿠앵트로', '15ml'),
      ('베네딕틴', '7.5ml'),
      ('파인애플 주스', '30ml'),
      ('레몬 주스', '15ml'),
      ('그레나딘 시럽', '15ml'),
    ],
    steps: ['모든 재료를 셰이커에 넣습니다.', '흔들어 고루 섞은 뒤 잔에 따릅니다.'],
    glass: '',
    note: _khanNote,
    source: _khan,
  ),
  Cocktail(
    name: '제주 마가리타',
    base: '허벅술',
    by: '그랜드 하얏트 제주',
    ingredients: [('허벅술', '90ml'), ('쿠앵트로', '15ml'), ('라임 주스', '15ml'), ('그레나딘 시럽', '15ml')],
    steps: ['모든 재료를 고루 섞습니다. (원문에는 섞는 방법이 따로 적혀 있지 않습니다)'],
    glass: '',
    note: _khanNote,
    source: _khan,
  ),
];

/// 영어 화면용. 분량 · 링크 · 날짜는 한국어판과 똑같이 둡니다(테스트가 확인).
const cocktailsEn = <Cocktail>[
  Cocktail(
    name: 'Gosori-sul Negroni Highball',
    base: 'Gosori-sul',
    by: 'Bartender Kim Do-hyung, BAR ZEST',
    ingredients: [
      ('Gosori-sul', '20ml'),
      ('Campari', '20ml'),
      ('Sweet vermouth', '20ml'),
      ('Tonic water', '60ml'),
      ('Cheonhyehyang (citrus) juice', '60ml'),
    ],
    steps: [
      'Fill a long glass with ice.',
      'Pour in the Gosori-sul, Campari and sweet vermouth.',
      'Add the tonic water.',
      'Gently float the cheonhyehyang juice on top to make a layer.',
    ],
    glass: 'Long glass',
    note: 'The source gives no name, so we named it after its description (a Gosori-sul Negroni topped with soda).',
    source: _gq,
  ),
  Cocktail(
    name: 'Jeju Sling',
    base: 'Heobeok-sul',
    by: 'Grand Hyatt Jeju',
    ingredients: [
      ('Heobeok-sul', '90ml'),
      ('Dry gin', '10~15ml'),
      ('Cointreau', '15ml'),
      ('Bénédictine', '7.5ml'),
      ('Pineapple juice', '30ml'),
      ('Lemon juice', '15ml'),
      ('Grenadine syrup', '15ml'),
    ],
    steps: ['Put all the ingredients in a shaker.', 'Shake until well mixed, then pour into a glass.'],
    glass: '',
    note: _khanNoteEn,
    source: _khanEn,
  ),
  Cocktail(
    name: 'Jeju Margarita',
    base: 'Heobeok-sul',
    by: 'Grand Hyatt Jeju',
    ingredients: [('Heobeok-sul', '90ml'), ('Cointreau', '15ml'), ('Lime juice', '15ml'), ('Grenadine syrup', '15ml')],
    steps: ['Mix all the ingredients well. (The source does not say how to mix them.)'],
    glass: '',
    note: _khanNoteEn,
    source: _khanEn,
  ),
];

/// 언어에 맞는 레시피 목록
List<Cocktail> cocktailsOf(AppLang lang) => lang == AppLang.en ? cocktailsEn : cocktails;
