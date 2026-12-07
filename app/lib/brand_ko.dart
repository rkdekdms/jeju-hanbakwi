// 한국어 문구. 뼈대(멤버 목록)는 brand.dart 의 Strings 입니다.
import 'app_lang.dart';
import 'brand.dart';
import 'models/sool.dart';
import 'sool_utils.dart';

class KoStrings extends Strings {
  const KoStrings();

  @override
  AppLang get lang => AppLang.ko;
  @override
  String get name => '탐라아라길';
  @override
  String get learningNotice => '학습용 샘플 화면입니다 · 실제 판매·예약이 아닙니다';

  // 지도(첫 탭)
  @override
  String get eyebrow => '공공데이터로 만든';
  @override
  String get title => '제주 양조장 지도';
  @override
  String get lead => '제주에서 술을 빚는 양조장과 그곳의 술을 지도에서 찾아봅니다.';
  @override
  String heroBreweries(int count) => '양조장 $count곳';
  @override
  String heroSools(int count) => '전통주 $count가지';
  @override
  String get mapNav => '지도';
  @override
  String get mapNote => '핀은 양조장 주소를 OpenStreetMap 으로 바꾼 대략 위치입니다. 찾아가기 전에 양조장에 확인하세요.';
  @override
  String get mapAll => '전체 보기';
  @override
  String mapSelected(String name) => '$name의 술만 보는 중';
  @override
  String get mapOnlyThis => '이 양조장 술만 보기';
  @override
  String get soolSameBrewery => '이 양조장의 다른 술';
  @override
  String get searchClear => '검색어 지우기';
  @override
  String searchEmpty(String query) => '“$query”에 맞는 술이 없어요. 이름 일부만 넣어 보세요.';
  @override
  String searchFound(int count) => '술 $count가지를 찾았어요 · 지도 아래 목록';
  @override
  String get searchPlaceholder => '술 이름이나 양조장으로 찾기';
  @override
  String get copiedAddress => '복사했어요';
  @override
  String get copyAddress => '주소 복사';
  @override
  String callPhone(String phone) => '전화 걸기: $phone';
  @override
  String get directionsLabel => '길찾기';
  @override
  String get directionsNaver => '네이버 지도';
  @override
  String get directionsKakao => '카카오맵';
  @override
  String get directionsNaverA11y => '네이버 지도로 길찾기';
  @override
  String get directionsKakaoA11y => '카카오맵으로 길찾기';
  @override
  String get mapZoomIn => '지도 확대';
  @override
  String get mapZoomOut => '지도 축소';
  @override
  String allChip(int count) => '전체 $count';
  @override
  String groupName(String group) => _groups[group] ?? group;

  // 칩은 익숙한 이름으로(탁주→막걸리 등). 카드의 주종은 원본 법적 분류를 그대로 보여 줍니다.
  static const _groups = {'탁주': '막걸리', '약주': '약주·청주', '증류주': '소주·증류주', '과실주': '과실주·와인', '리큐르': '리큐르'};
  @override
  String kindName(String kind) => kind;
  @override
  String cityName(String city) => city;
  @override
  String pinSummary(int count, bool exact) => '술 $count가지 · ${exact ? '주소 위치' : '대략 위치'}';
  @override
  String pinLabel(String name, int count) => '$name, 술 $count가지';
  @override
  String get sourceTitle => '자료 출처';
  @override
  String get sourceDataLabel => '술 정보';
  @override
  String sourceLink(String name) => '공공데이터포털 「$name」';
  @override
  String get sourceVersionLabel => '기준';
  @override
  String get sourceLicenseLabel => '이용 조건';
  @override
  String get sourceMapLabel => '지도';
  @override
  String get sourceMap => '© OpenStreetMap 기여자 © CARTO';
  @override
  String get sourcePhotoLabel => '상품 사진';
  @override
  String get sourcePhoto => '더술닷컴(카드마다 링크) · 학습용';
  @override
  String get productPhotoCredit => '사진 · 더술닷컴';
  @override
  String officialPhotoCredit(String credit) => '사진 · $credit';
  @override
  String placePhotoCredit(String credit, String license) => '사진 · $credit · $license';
  @override
  String productPhotoLabel(String name) => '$name 상품 사진';

  // 추천 탭
  @override
  String get pairingNav => '추천';
  @override
  String get recommendTitle => '제주 술 추천';
  @override
  String get recommendByFood => '음식으로';
  @override
  String get recommendByTaste => '취향으로';
  @override
  String get recommendByGift => '선물 고르기';
  @override
  String get recommendByCocktail => '홈 칵테일';
  @override
  String get recommendHintFood => '먹을 음식에 맞춰';
  @override
  String get recommendHintTaste => '내 입맛에 맞춰';
  @override
  String get recommendHintGift => '마음을 전할 때';
  @override
  String get recommendHintCocktail => '집에서 만들어요';
  String get recommendByRoulette => '아무거나 골라줘';
  String get recommendHintRoulette => '고르기 어려울 땐';
  String get rouletteBadge => '오늘의 한 병';
  String get rouletteLead => '고르기 어려울 땐 맡겨 보세요. 제주 술 한 가지를 뽑아 드려요.';
  String get rouletteSpin => '한 병 뽑기';
  String get rouletteAgain => '다시 뽑기';
  String get rouletteSpinning => '고르는 중…';
  String get rouletteLoading => '술 목록을 불러오는 중이에요.';
  String get rouletteEmpty => '뽑을 술이 아직 없어요.';
  @override
  String get giftTitle => '선물 고르기';
  @override
  String get giftLead => '누구에게 줄지, 예산, 취향을 적으면 선물하기 좋은 제주 술 3가지를 골라 드립니다.';
  @override
  String get giftWho => '누구에게 * (예: 부모님 환갑, 직장 상사)';
  @override
  String get giftBudget => '예산 (예: 5만 원대)';
  @override
  String get giftTaste => '취향 · 바라는 점 (예: 순한 걸로, 달콤한 걸로)';
  @override
  String get giftButton => '선물 추천받기';
  @override
  List<GiftExample> get giftExamples => const [
    GiftExample('부모님 환갑', '5만 원대', '순한 걸로', '부모님 환갑'),
    GiftExample('직장 상사', '3만 원대', '깔끔한 걸로', '직장 상사'),
    GiftExample('친구 집들이', '', '달콤한 걸로', '친구 집들이'),
    GiftExample('아버지', '', '독한 걸로', '아버지'),
  ];
  @override
  String get giftIdle => '받는 사람을 적거나 아래 예시를 눌러 보세요.';
  @override
  String get giftLoading => '선물할 술을 찾는 중이에요… AI 가 고를 때는 몇 초 걸려요.';
  @override
  String get giftEmpty => '선물로 어울리는 술을 찾지 못했어요. 바라는 점을 바꿔 보세요.';
  @override
  String giftResult(int total) => '선물하기 좋은 술 $total가지';
  @override
  String get giftNote => '수상 이력과 도수로 고른 간단 추천이에요. AI 추천은 무료 횟수가 남아 있을 때 나와요.';
  @override
  String get giftNoteAi => 'AI 추천 = AI 가 술 40가지의 소개 글을 읽고 고른 술(설명은 AI 가 쓴 글이라 틀릴 수 있어요). 가격은 자료에 없어서 예산은 분위기로만 반영해요.';
  @override
  String giftPick(SoolPick pick) => pick.reason;
  @override
  String get recommendLead => '어울리는 제주 술을 골라 드려요.';
  @override
  String get pairingTitle => '음식에 맞는 제주 술';
  @override
  String get pairingLead => '음식 이름을 넣으면 가장 잘 어울리는 제주 술 3가지를 골라 드립니다.';
  @override
  String get pairingPlaceholder => '예: 삼겹살, 광어회, 치킨';
  @override
  String get pairingButton => '찾기';
  @override
  List<FoodExample> get pairingExamples => const [
    FoodExample('삼겹살', '삼겹살'),
    FoodExample('광어회', '광어회'),
    FoodExample('갈치조림', '갈치조림'),
    FoodExample('치킨', '치킨'),
    FoodExample('치즈', '치즈'),
    FoodExample('파스타', '파스타'),
  ];
  @override
  String get pairingIdle => '음식 이름을 넣거나 아래 예시를 눌러 보세요.';
  @override
  String get pairingLoading => '어울리는 술을 찾는 중이에요… AI 가 고를 때는 몇 초 걸려요.';
  @override
  String pairingEmpty(String food) => "'$food' 에 어울린다고 적힌 술을 찾지 못했어요. 다른 음식 이름으로 찾아보세요.";
  @override
  String pairingResult(String food, int total) => "'$food' 에 어울리는 술 $total가지";
  @override
  String get pairingNote => '직접 언급 = 소개 글에 그 음식이 나온 술 · 그 밖에는 같은 갈래(해산물, 돼지고기 …)의 음식이 소개 글에 나온 술입니다.';
  @override
  String get pairingNoteAi =>
      'AI 추천 = AI 가 술 40가지의 소개 글을 읽고 고른 술(설명은 AI 가 쓴 글이라 틀릴 수 있어요) · 그 뒤는 소개 글에 그 음식이나 같은 갈래 음식이 나온 술입니다.';
  @override
  String aiFreeLeft(int left, int total) => 'AI 추천 무료 $left번 남았어요 (기기마다 $total번)';
  @override
  String get aiOwnKey => '내 API 키로 AI 추천을 받았어요.';
  @override
  String get aiUsed => '무료 AI 추천을 다 썼어요. 지금은 AI 없이 고른 간단 추천이에요.';
  @override
  String get aiLimited => '오늘은 이 인터넷(같은 IP)에서 무료 AI 추천이 많이 쓰였어요. 지금은 간단 추천이에요.';
  @override
  String get aiKeyError => '넣은 API 키로 AI 를 부르지 못했어요. 키가 맞는지 확인해 주세요. 지금은 간단 추천이에요.';
  @override
  String get aiKeyTitle => '내 Gemini API 키로 AI 추천 계속 쓰기';
  @override
  String get aiKeyHelp => '구글 AI Studio 에서 무료로 키를 만들 수 있어요.';
  @override
  String get aiKeyHelpLink => '키 만들기 (aistudio.google.com)';
  @override
  String get aiKeyLabel => 'Gemini API 키';
  @override
  String get aiKeyPlaceholder => 'AIza…로 시작하는 키';
  @override
  String get aiKeySave => '저장';
  @override
  String get aiKeyBadShape => '키 모양이 아니에요. 영문 · 숫자 20자 이상을 그대로 붙여 넣어 주세요.';
  @override
  String aiKeySaved(String masked) => '저장한 키: $masked';
  @override
  String get aiKeyClear => '키 지우기';
  @override
  String get aiKeyPrivacy => '키는 이 기기에만 저장돼요. 추천을 찾을 때만 우리 서버를 거쳐 구글로 보내고, 서버에는 남기지 않아요.';
  @override
  String pairingPick(SoolPick pick) => pickNote(pick);

  @override
  String get tasteTitle => '나에게 맞는 제주 술';
  @override
  String get tasteLead => '세 가지만 고르면 내 취향에 가장 잘 맞는 술 3가지를 골라 드립니다.';
  @override
  String get cocktailTitle => '제주 술로 만드는 홈 칵테일';
  @override
  String get cocktailLead => '목록에 있는 제주 술 하나에 집에 흔한 재료만 더하는 간단한 배합입니다.';
  @override
  String get cocktailNote => '양조장 공식 레시피가 아니라, 널리 알려진 칵테일 모양에 제주 술을 넣어 본 학습용 배합입니다. 숫자는 잔에 붓는 비율입니다.';
  @override
  String get cocktailBase => '바탕 술';
  @override
  String get cocktailTip => '팁';
  @override
  String get notesTitle => '내 칵테일 노트';
  @override
  String get notesLead => '직접 만들어 본 배합을 적어 두세요. 이 기기에만 저장되고 다른 사람에게는 보이지 않습니다.';
  @override
  String get notesBadge => '내가 적은 배합 · 확인되지 않은 비율';
  @override
  String get notesEmpty => '아직 적은 노트가 없습니다. 위 홈 칵테일에서 시작해 나만의 비율을 적어 보세요.';
  @override
  String get notesAdd => '노트 적기';
  @override
  String get notesSool => '바탕 술';
  @override
  String get notesSoolPick => '술을 고르세요';
  @override
  String get notesName => '이름';
  @override
  String get notesIngredients => '재료와 비율(줄마다 하나)';
  @override
  String get notesIngredientsHint => '예) 고소리술 1\n토닉워터 3\n레몬 한 조각';
  @override
  String get notesMemo => '메모(선택)';
  @override
  String get notesRating => '내 별점';
  @override
  String get notesFromRecipe => '이 술의 홈 칵테일 배합에서 시작하기';
  @override
  String get notesSave => '저장';
  @override
  String get notesCancel => '취소';
  @override
  String get notesEdit => '고치기';
  @override
  String get notesDelete => '지우기';
  @override
  String get notesDeleteConfirm => '이 노트를 지울까요? 되돌릴 수 없습니다.';
  @override
  String get notesErrSool => '바탕 술을 골라 주세요.';
  @override
  String get notesErrName => '이름을 적어 주세요.';
  @override
  String get notesErrIngredients => '재료와 비율을 적어 주세요.';
  @override
  String get notesErrFull => '노트는 50개까지 적을 수 있습니다. 안 쓰는 노트를 지워 주세요.';
  @override
  List<TasteQuestion> get tasteQuestions => const [
    TasteQuestion('strength', '술을 얼마나 즐기세요?', [
      TasteOption('light', '가볍게', '13도 아래'),
      TasteOption('medium', '적당히', '13~25도'),
      TasteOption('strong', '진하게', '25도 이상'),
    ]),
    TasteQuestion('taste', '어떤 맛을 좋아하세요?', [
      TasteOption('sweet', '달콤한', '단맛 · 꿀'),
      TasteOption('sour', '새콤상큼한', '산미 · 상쾌'),
      TasteOption('bitter', '쌉쌀묵직한', '진한 · 깊은'),
      TasteOption('clean', '깔끔담백한', '부드러운 목넘김'),
    ]),
    TasteQuestion('scent', '끌리는 재료나 향은?', [
      TasteOption('citrus', '감귤 · 과일', ''),
      TasteOption('grain', '곡물 · 누룩', '좁쌀 · 쌀 · 메밀'),
      TasteOption('herb', '꽃 · 약초', '동백 · 약재 · 커피'),
      TasteOption('any', '상관없어요', ''),
    ]),
  ];
  @override
  String get tasteButton => '추천 받기';
  @override
  String get tasteReset => '다시 고르기';
  @override
  String get tasteNeedAll => '세 가지를 모두 고르면 추천을 받을 수 있어요.';
  @override
  String get tasteLoading => '취향에 맞는 술을 고르는 중이에요…';
  @override
  String get tasteEmpty => '고른 취향에 맞는 술을 찾지 못했어요. 다른 답으로 골라 보세요.';
  @override
  String tasteResult(int total) => '내 취향에 맞는 제주 술 $total가지';
  @override
  String get tasteNote => '도수 범위 · 소개 글에 나온 맛 낱말 · 재료로 점수를 매겨 가장 높은 3가지를 보여 줍니다.';
  @override
  String tastePick(List<String> reasons) => reasons.join(' · ');

  // 경험하기 탭
  @override
  String get visitTitle => '경험하기';
  @override
  String get visitLead => '제주에서 실제로 운영 중인 술 빚기 · 증류 체험';
  @override
  String visitCount(int items, int places) => '체험 $items가지 · $places곳';
  @override
  String visitChecked(String date) => '공식 안내 확인 $date';
  @override
  String get visitLoading => '체험 정보를 불러오는 중이에요…';
  @override
  String get visitEmpty => '지금 소개할 체험이 없어요.';
  @override
  String get visitSource => '공식 안내 보기 →';
  @override
  String get visitNotice =>
      '요금 · 시간 · 운영 여부는 바뀔 수 있습니다. 가기 전에 각 곳의 공식 안내나 전화로 꼭 확인하고 예약하세요. 양조장 견학은 첫 화면의 지도에서 찾을 수 있습니다.';
  @override
  String get visitDuration => '시간';
  @override
  String get visitPrice => '요금';
  @override
  String get visitBooking => '예약';
  @override
  String get visitContact => '문의';
  @override
  String get visitAddress => '주소';
  @override
  String visitPrograms(int count) => '체험 프로그램 $count가지 보기';
  @override
  String get visitHomepage => '홈페이지';
  @override
  String get visitInstagram => '인스타그램';
  @override
  String get visitAmenities => '편의 정보';
  @override
  String get visitFacilities => '편의시설';
  @override
  String get visitKids => '키즈존';
  @override
  String get visitSameDay => '당일 예약';
  @override
  String get visitAccessible => '장애인 편의';
  @override
  String get visitLanguage => '외국어 안내';
  @override
  String get visitProgramsTitle => '체험 프로그램';

  // 술 카드
  @override
  String get soolNoIntro => '원본 데이터에 소개 글이 없습니다.';
  @override
  String get soolAwards => '수상';
  @override
  String awardsCount(int count) => '수상 $count건';
  @override
  String get soolMore => '자세히 보기';
  @override
  String get detailIntro => '소개';
  @override
  String get detailFeature => '특징 · 어울리는 음식';
  @override
  String get detailAddress => '양조장 주소';
  @override
  String get detailHomepage => '홈페이지';
  @override
  String shelfMore(int shown, int total) => '더 보기 ($shown / $total)';
  @override
  String get sheetClose => '닫기';
  @override
  String get soolEmpty => '이 갈래의 술은 아직 목록에 없어요.';
  @override
  String get soolLoading => '제주의 술을 불러오는 중이에요…';
  @override
  String get chatOpen => '술 상담';
  @override
  String get chatTitle => '제주 술 상담';
  @override
  String get chatReset => '새 대화';
  @override
  String get chatGreeting => '안녕하세요! 제주 술이 궁금하면 물어보세요. 술 이름, 함께 먹을 음식, 좋아하는 맛 무엇이든 좋아요.';
  @override
  List<String> get chatExamples => const ['고소리술은 어떤 술이야?', '갈치조림에 어울리는 술', '달콤하고 순한 술 추천해 줘'];
  @override
  String get chatPlaceholder => '제주 술에 대해 물어보세요';
  @override
  String get chatSend => '보내기';
  @override
  String get chatLoading => '답을 쓰고 있어요…';
  @override
  String chatFreeLeft(int left, int total) => '오늘 AI 상담 무료 $left번 남았어요 (하루 $total번)';
  @override
  String get chatNotice => '만 19세 이상만 이용해 주세요. 운전 전에는 마시지 마세요.';
  @override
  String get soolRetry => '다시 불러오기';
  @override
  String errorMessage(String serverMessage) => serverMessage;
  @override
  String cannotOpen(String url) => '열 수 없어요: $url';

  // 즐겨찾기
  @override
  String favoriteChip(int count) => '♥ 즐겨찾기 $count';
  @override
  String favoriteAdd(String name) => '$name 즐겨찾기에 넣기';
  @override
  String favoriteRemove(String name) => '$name 즐겨찾기에서 빼기';
  @override
  String get favoriteMark => '즐겨찾기한 술';
  @override
  String get favoriteEmpty => '아직 즐겨찾기한 술이 없어요. 술 카드의 ♡ 를 누르면 여기에 모입니다.';
  @override
  String get favoriteNote => '즐겨찾기는 이 기기에만 저장됩니다.';
  @override
  String get ratingMine => '내 별점';
  @override
  String ratingLabel(String name) => '$name 내 별점';
  @override
  String ratingStar(int n) => '별 $n개';
  @override
  String ratingMark(int n) => '내 별점 $n';
  @override
  String ratingChip(int count) => '★ 내 별점 높은 순 $count';
  @override
  String get ratingEmpty => '아직 별점을 매긴 술이 없어요. 술 카드의 별을 누르면 여기에 높은 순으로 모입니다.';
  @override
  String get ratingNote => '내 별점은 이 기기에만 저장되는 나만의 기록입니다. 같은 별을 다시 누르면 지워집니다.';

  // 나이 확인
  @override
  String get ageQuestion => '만 19세 이상이신가요?';
  @override
  String get ageBody => '이 앱은 술을 다룹니다. 만 19세 이상만 볼 수 있습니다.';
  @override
  String get ageYes => '네, 만 19세 이상입니다';
  @override
  String get ageNo => '아니요';
  @override
  String get ageDeclinedTitle => '만 19세 이상만 볼 수 있어요';
  @override
  String get ageDeclinedBody => '이 앱은 전통주를 소개하는 곳이라, 만 19세 미만은 들어올 수 없습니다.';
  @override
  String get ageRetry => '잘못 눌렀어요, 다시 답하기';

  // 바닥글
  @override
  String get footerCompany => '탐라아라길 양조장';
  @override
  String get footerAbout => "제주의 옛 이름 '탐라'와 전통 증류소주 '아락'을 합친 이름입니다.";
  @override
  String get footerTrade => '전통주와 함께 제주의 농산물과 특산품을 알리고 유통합니다.';
  @override
  String get footerCeo => '대표 장미현';
  @override
  String get footerPlace => '제주특별자치도 제주시 구좌읍';
  @override
  String get footerCopyright => '© 2026 탐라아라길';
  @override
  String get aboutOpen => '탐라아라길 소개';
  @override
  String get drinkWarning =>
      '경고: 지나친 음주는 뇌졸중, 기억력 손상이나 치매를 유발합니다. 음주운전은 자신과 다른 사람의 생명을 위태롭게 할 수 있습니다. 임신 중 음주는 기형아 출생 위험을 높입니다.';
}
