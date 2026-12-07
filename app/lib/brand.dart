/// 서비스 이름과 화면 문구. 문구를 바꾸려면 여기(뼈대)와 brand_ko.dart · brand_en.dart 만 고치세요.
/// (웹 web/src/lib/brand.ts 의 TAMRA 와 같은 글)
/// 탐라아라길 = 탐라(제주의 옛 이름) + 아락(전통 증류 소주).
/// 과제 조건 때문에 문구는 술을 권하지 않고 재료·사람·과정을 설명하는 말로만 씁니다.
///
/// 한국어와 영어가 같은 이름의 문구를 모두 갖도록 [Strings] 를 뼈대로 두고,
/// 두 언어 클래스가 이것을 구현(implements)합니다. 한쪽에 문구를 빠뜨리면 컴파일이 되지 않습니다.
/// 화면에서는 `context.strings` (app_scope.dart)로 지금 언어의 문구를 꺼냅니다.
library;

import 'app_lang.dart';
import 'brand_en.dart';
import 'brand_ko.dart';
import 'models/sool.dart';

abstract class Strings {
  const Strings();

  static const ko = KoStrings();
  static const en = EnStrings();
  static Strings of(AppLang lang) => lang == AppLang.en ? en : ko;

  // 언어 바꾸기 버튼의 글은 언어와 상관없이 같습니다.
  // 한국어를 못 읽는 사람도 "English" 를, 영어를 못 읽는 사람도 "한국어"를 찾을 수 있게 각 언어로 적습니다.
  static const langLabel = '언어 / Language';
  static String langName(AppLang lang) => lang == AppLang.en ? 'English' : '한국어';

  AppLang get lang;
  String get name;
  String get learningNotice;

  // 지도(첫 탭)
  String get eyebrow;
  String get title;
  String get lead;
  // 머리글 아래 숫자 요약 칩 두 개. 숫자는 화면이 감귤색으로 강조합니다.
  String heroBreweries(int count);
  String heroSools(int count);
  String get mapNav;
  String get mapNote;
  String get mapAll;
  String mapSelected(String name);
  String get mapOnlyThis;
  String get soolSameBrewery;
  String get searchClear;
  String searchEmpty(String query);
  String searchFound(int count); // 검색창 아래: 찾은 술 수(목록이 지도 아래라 바로 안 보여서)
  String get searchPlaceholder;
  String get copiedAddress;
  String get copyAddress;
  String callPhone(String phone); // 전화 버튼의 툴팁 · 화면 읽기 글(버튼에는 번호만 보입니다)
  // 핀 창의 길찾기: 버튼에는 짧은 이름만, 화면 읽기 프로그램 · 툴팁에는 뜻을 다 적은 글(A11y)을 씁니다.
  String get directionsLabel;
  String get directionsNaver;
  String get directionsKakao;
  String get directionsNaverA11y;
  String get directionsKakaoA11y;
  String get mapZoomIn;
  String get mapZoomOut;
  String allChip(int count);

  /// 갈래 칩 이름. [group] 은 거르기에 쓰는 한국어 값(탁주 · 약주 …) 그대로 받습니다.
  String groupName(String group);

  /// 원본 주종(예: "탁주(고도)"). 서버는 언어와 상관없이 한국어로 주므로 화면이 바꿉니다.
  String kindName(String kind);

  /// "제주시" · "서귀포시"(cityOf 결과)
  String cityName(String city);
  String pinSummary(int count, bool exact);
  String pinLabel(String name, int count);
  String get sourceTitle;
  // 지도 탭 맨 아래 "자료 출처" 표(이름표 + 내용). 한 줄로 이어 쓰면 읽기 어려워 나눕니다(웹과 같음).
  String get sourceDataLabel;
  String sourceLink(String name);
  String get sourceVersionLabel;
  String get sourceLicenseLabel;
  String get sourceMapLabel;
  String get sourceMap;
  String get sourcePhotoLabel;
  String get sourcePhoto;
  String get productPhotoCredit;
  String officialPhotoCredit(String credit);
  String placePhotoCredit(String credit, String license);
  String productPhotoLabel(String name);

  // 추천 탭
  String get pairingNav;
  String get recommendTitle;
  String get recommendLead;
  String get recommendByFood;
  String get recommendByTaste;
  String get recommendByGift;
  String get recommendByCocktail;
  String get recommendHintFood;
  String get recommendHintTaste;
  String get recommendHintGift;
  String get recommendHintCocktail;
  String get recommendByRoulette;
  String get recommendHintRoulette;
  String get rouletteBadge;
  String get rouletteLead;
  String get rouletteSpin;
  String get rouletteAgain;
  String get rouletteSpinning;
  String get rouletteLoading;
  String get rouletteEmpty;
  String get giftTitle;
  String get giftLead;
  String get giftWho;
  String get giftBudget;
  String get giftTaste;
  String get giftButton;
  List<GiftExample> get giftExamples;
  String get giftIdle;
  String get giftLoading;
  String get giftEmpty;
  String giftResult(int total);
  String get giftNote;
  String get giftNoteAi;
  String giftPick(SoolPick pick);
  String get pairingTitle;
  String get pairingLead;
  String get pairingPlaceholder;
  String get pairingButton;
  List<FoodExample> get pairingExamples;
  String get pairingIdle;
  String get pairingLoading;
  String pairingEmpty(String food);
  String pairingResult(String food, int total);
  String get pairingNote;
  String get pairingNoteAi;
  // AI 사용 횟수 · 내 API 키(docs/api.md "AI 사용 횟수"). 무료 3번 뒤에는 간단 추천만, 내 키를 넣으면 AI 추천.
  String aiFreeLeft(int left, int total);
  String get aiOwnKey;
  String get aiUsed;
  String get aiLimited;
  String get aiKeyError;
  String get aiKeyTitle;
  String get aiKeyHelp;
  String get aiKeyHelpLink;
  String get aiKeyLabel;
  String get aiKeyPlaceholder;
  String get aiKeySave;
  String get aiKeyBadShape;
  String aiKeySaved(String masked);
  String get aiKeyClear;
  String get aiKeyPrivacy;

  /// 추천 카드에 붙일 이유 글. 서버의 이유는 한국어뿐이라, 영어에서는 짧은 꼬리표만 붙입니다.
  String pairingPick(SoolPick pick);

  String get tasteTitle;
  String get tasteLead;
  // 추천 탭 아래: 제주 술로 만드는 홈 칵테일
  String get cocktailTitle;
  String get cocktailLead;
  String get cocktailNote;
  String get cocktailBase;
  String get cocktailTip;
  // 내 칵테일 노트(이 기기에만 저장, 남에게 보이지 않음)
  String get notesTitle;
  String get notesLead;
  String get notesBadge;
  String get notesEmpty;
  String get notesAdd;
  String get notesSool;
  String get notesSoolPick;
  String get notesName;
  String get notesIngredients;
  String get notesIngredientsHint;
  String get notesMemo;
  String get notesRating;
  String get notesFromRecipe;
  String get notesSave;
  String get notesCancel;
  String get notesEdit;
  String get notesDelete;
  String get notesDeleteConfirm;
  String get notesErrSool;
  String get notesErrName;
  String get notesErrIngredients;
  String get notesErrFull;
  List<TasteQuestion> get tasteQuestions;
  String get tasteButton;
  String get tasteReset;
  String get tasteNeedAll;
  String get tasteLoading;
  String get tasteEmpty;
  String tasteResult(int total);
  String get tasteNote;
  String tastePick(List<String> reasons);

  // 경험하기 탭
  String get visitTitle;
  String get visitLead;
  String visitCount(int items, int places);
  String visitChecked(String date);
  String get visitLoading;
  String get visitEmpty;
  String get visitSource;
  String get visitNotice;
  String get visitDuration;
  String get visitPrice;
  String get visitBooking;
  String get visitContact;
  String get visitAddress;
  // 곳 카드를 펼치면 보이는 체험 프로그램 · 편의 정보(원문에 있는 곳만)
  String visitPrograms(int count);
  String get visitHomepage;
  String get visitInstagram;
  String get visitAmenities;
  String get visitFacilities;
  String get visitKids;
  String get visitSameDay;
  String get visitAccessible;
  String get visitLanguage;
  String get visitProgramsTitle; // 자세히 보기의 "체험 프로그램" 제목

  // 술 카드
  String get soolNoIntro;
  String get soolAwards;
  String awardsCount(int count);
  String get soolMore;
  String get detailIntro;
  String get detailFeature;
  String get detailAddress;
  String get detailHomepage;
  String shelfMore(int shown, int total);
  String get sheetClose;
  String get soolEmpty;
  String get soolLoading;
  // 술 안내 챗봇(ChatScreen). 어느 탭에서나 오른쪽 아래 단추로 엽니다.
  String get chatOpen;
  String get chatTitle;
  String get chatReset;
  String get chatGreeting;
  List<String> get chatExamples;
  String get chatPlaceholder;
  String get chatSend;
  String get chatLoading;
  String chatFreeLeft(int left, int total);
  String get chatNotice;
  String get soolRetry;

  /// 불러오기 오류 문구. [serverMessage] 는 api_client 가 만든 한국어 문구입니다.
  String errorMessage(String serverMessage);
  String cannotOpen(String url);

  // 즐겨찾기(이 기기에만 저장)
  String favoriteChip(int count);
  String favoriteAdd(String name);
  String favoriteRemove(String name);
  String get favoriteMark;
  String get favoriteEmpty;
  String get favoriteNote;
  // 내 별점(각자 기록용, 이 기기에만 저장. 다른 사람의 별점 · 평균은 없음)
  String get ratingMine;
  String ratingLabel(String name);
  String ratingStar(int n);
  String ratingMark(int n);
  String ratingChip(int count);
  String get ratingEmpty;
  String get ratingNote;

  // 나이 확인
  String get ageQuestion;
  String get ageBody;
  String get ageYes;
  String get ageNo;
  String get ageDeclinedTitle;
  String get ageDeclinedBody;
  String get ageRetry;

  // 맨 위 ⓘ 로 여는 회사 소개 창(about_sheet.dart). 웹 맨 아래 정보칸과 같은 문구를 씁니다.
  // 회사 사실은 과제 소개 영상(2026년 11월)에서 확인한 것만 씁니다.
  String get aboutOpen; // ⓘ 버튼 안내(툴팁 · 화면 읽기)
  String get footerCompany;
  String get footerAbout;
  String get footerTrade;
  String get footerCeo;
  String get footerPlace;
  String get footerCopyright;
  String get drinkWarning;
}

/// 취향 질문 하나. [key] 는 서버 쿼리 이름(strength · taste · scent).
class TasteQuestion {
  const TasteQuestion(this.key, this.question, this.options);
  final String key;
  final String question;
  final List<TasteOption> options;
}

/// 취향 질문의 보기 하나. [value] 는 서버에 보내는 값, [hint] 는 작은 설명(없으면 빈 글).
class TasteOption {
  const TasteOption(this.value, this.label, this.hint);
  final String value;
  final String label;
  final String hint;
}

/// 선물 예시 칩 하나. 서버가 한국어 글로 읽으므로 [who] · [budget] · [taste] 는 한국어, [label] 만 지금 언어입니다.
class GiftExample {
  const GiftExample(this.who, this.budget, this.taste, this.label);
  final String who;
  final String budget;
  final String taste;
  final String label;
}

/// 음식 예시 칩 하나. 서버는 한국어 소개 글에서 음식을 찾으므로 [value](한국어)를 보내고,
/// 칩에는 [label](지금 언어)을 보여 줍니다.
class FoodExample {
  const FoodExample(this.value, this.label);
  final String value;
  final String label;
}

/// 관리자 모드 문구(웹 brand.ts 의 ADMIN 과 같음). 관리자는 한국어를 쓰는 운영자 한 사람이라 한국어만 둡니다.
class AdminText {
  static const title = '관리자 모드';
  static const lead = '제주 술과 경험하기 체험 정보를 찾고, 고치고, 새로 넣고, 숨깁니다. 숨긴 것은 화면에 나오지 않고 언제든 되살릴 수 있어요.';
  static const tabs = {'sools': '술', 'experiences': '경험하기 체험', 'ai': 'AI 비서'};
  static const open = '관리자';
  static const passwordLabel = '관리자 비밀번호';
  static const enter = '들어가기';
  static const logout = '나가기';
  static const searchPlaceholder = '이름 · 양조장 · 주종 · 주소로 찾기';
  static const statuses = {'all': '전체', 'visible': '보이는 술', 'hidden': '숨긴 술'};
  static const add = '새 술 넣기';
  static const edit = '고치기';
  static const hide = '숨기기';
  static const restore = '되살리기';
  static const hiddenBadge = '숨김';
  static const loading = '불러오는 중이에요…';
  static const empty = '찾는 술이 없어요.';
  static const retry = '다시 불러오기';
  static String count(int shown, int total) => shown < total ? '$total가지 중 $shown가지' : '$total가지';
  static const more = '더 보기';
  static const moreLoading = '더 불러오는 중…';
  static String formEdit(String name) => '$name 고치기';
  static const save = '저장';
  static const cancel = '취소';
  static const saved = '저장했어요.';
  static String confirmHide(String name) => "'$name'을(를) 숨길까요? 지도 · 추천 · 챗봇에서 빠지고, 나중에 되살릴 수 있어요.";
  static const englishNote = '영어 화면의 글(api/data/sools_en.json)은 여기서 바뀌지 않아요. 새 술은 영어 화면에서도 한국어로 보여요.';
  static const fields = {
    'name': '이름 *',
    'kind': '주종 * (예: 탁주(저도), 증류주)',
    'abv': '도수(%)',
    'volume_ml': '용량(ml)',
    'brewery': '양조장 *',
    'address': '주소',
    'phone': '문의 전화',
    'homepage': '홈페이지(https://…)',
    'lat': '위도',
    'lng': '경도',
    'intro': '소개',
    'feature': '특징 · 어울리는 음식',
    'awards': '수상(한 줄에 하나)',
  };
}

/// 관리자 모드 > AI 비서 문구(웹 brand.ts 의 ADMIN_AI 와 같음).
class AdminAiText {
  static const lead = '하고 싶은 일을 말로 적으면 AI(Gemini)가 할 일을 짜 줘요. 확인을 눌러야 반영되고, 지우기는 없이 숨기기만 해요.';
  static const label = 'AI에게 시킬 일';
  static const placeholder = '예: 한라 생막걸리(탁주 저도, 6%, 750ml, 한라양조) 새로 넣어 줘';
  static const send = 'AI에게 시키기';
  static const thinking = 'AI가 생각하는 중…';
  static const nothing = '할 일을 찾지 못했어요. 더 자세히 적어 주세요.';
  static String apply(int n) => '$n개 반영하기';
  static const applying = '반영하는 중…';
  static const discard = '버리기';
  static const doneNote = '반영했어요. 술 · 경험하기 탭에서 확인해 보세요.';
}

/// 관리자 모드 > 경험하기 체험 문구. 관리자 화면은 한국어만 둡니다(웹 brand.ts 의 ADMIN_EXPERIENCE 와 같음).
class AdminExperienceText {
  static const searchPlaceholder = '곳 이름 · 지역 · 체험 종류 · 프로그램으로 찾기';
  static const statuses = {'all': '전체', 'visible': '보이는 곳', 'hidden': '숨긴 곳'};
  static const add = '새 곳 넣기';
  static const empty = '찾는 곳이 없어요.';
  static String count(int shown, int total) => shown < total ? '$total곳 중 $shown곳' : '$total곳';
  static String programs(int n) => '프로그램 $n개';
  static String formEdit(String name) => '$name 고치기';
  static String confirmHide(String name) => "'$name'을(를) 숨길까요? 경험하기 화면에서 빠지고, 나중에 되살릴 수 있어요.";
  static const englishNote =
      '영어 화면의 글(api/data/experiences_en.json)은 여기서 바뀌지 않아요. 사진 · 편의 정보는 출처가 있는 자료라 여기서 고치지 않고, 새 곳은 사진 없이 보여요.';
  static const programsTitle = '체험 프로그램';
  static const addProgram = '프로그램 더하기';
  static const removeProgram = '빼기';
  static String programLabel(int n) => '프로그램 $n';
  static const fields = {
    'slug': '주소 이름 * (영문 소문자 · 숫자 · -, 넣은 뒤에는 못 바꿈)',
    'name': '곳 이름 *',
    'area': '지역(예: 제주시 애월읍)',
    'contact': '대표 문의 전화',
    'booking': '예약 조건 · 휴무',
    'address': '주소',
    'homepage': '홈페이지(https://…)',
    'instagram': '인스타그램(https://…)',
    'source': '원문 안내 주소(https://…)',
    'checked': '원문 확인한 날(예: 2026-12-07)',
    'intro': '한 줄 소개',
    'kinds': '체험 종류(한 줄에 하나, 카드 꼬리표)',
  };
  static const programFields = {
    'title': '프로그램 이름 *',
    'what': '무엇을 하나',
    'duration': '걸리는 시간',
    'price': '요금',
    'booking': '예약 조건',
    'contact': '문의 전화',
  };
}
