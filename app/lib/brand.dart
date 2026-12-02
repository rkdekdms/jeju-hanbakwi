/// 서비스 이름과 화면 문구. 문구를 바꾸려면 여기만 고치세요. (웹 web/src/lib/brand.ts 의 TAMRA 와 같은 글)
/// 탐라아라길 = 탐라(제주의 옛 이름) + 아락(전통 증류 소주).
/// 과제 조건 때문에 문구는 술을 권하지 않고 재료·사람·과정을 설명하는 말로만 씁니다.
class Brand {
  static const name = '탐라아라길';
  static const learningNotice = '학습용 샘플 화면입니다 · 실제 판매·예약이 아닙니다';

  // 지도(첫 탭)
  static const eyebrow = '공공데이터로 보는 제주 양조장';
  static const title = '제주 양조장 지도';
  static const lead = '제주에서 술을 빚는 양조장과 그곳의 술을 지도에서 찾아봅니다.';
  static String heroCount(int breweries, int sools) => '양조장 $breweries곳 · 술 $sools가지';
  static const mapNav = '지도';
  static const mapNote = '핀은 양조장 주소를 OpenStreetMap 으로 바꾼 대략 위치입니다. 찾아가기 전에 양조장에 확인하세요.';
  static const mapAll = '전체 보기';
  static String mapSelected(String name) => '$name의 술만 보는 중';
  static const mapOnlyThis = '이 양조장 술만 보기';
  static const mapZoomIn = '지도 확대';
  static const mapZoomOut = '지도 축소';
  static const productPhotoCredit = '사진 · 더술닷컴';
  static String officialPhotoCredit(String credit) => '사진 · $credit';
  static String placePhotoCredit(String credit, String license) => '사진 · $credit · $license';

  // 추천 탭
  static const pairingNav = '추천';
  static const recommendTitle = '제주 술 추천';
  static const recommendLead = '먹을 음식으로, 또는 내 취향으로 어울리는 제주 술을 골라 드립니다.';
  static const pairingTitle = '음식에 맞는 제주 술';
  static const pairingLead = '음식 이름을 넣으면 공공데이터 소개 글을 읽고 가장 잘 어울리는 제주 술 3가지를 골라 드립니다.';
  static const pairingPlaceholder = '예: 삼겹살, 광어회, 치킨';
  static const pairingButton = '찾기';
  static const pairingExamples = ['삼겹살', '광어회', '갈치조림', '치킨', '치즈', '파스타'];
  static const pairingIdle = '음식 이름을 넣거나 아래 예시를 눌러 보세요.';
  static const pairingLoading = '어울리는 술을 찾는 중이에요… AI 가 고를 때는 몇 초 걸려요.';
  static String pairingEmpty(String food) => "'$food' 에 어울린다고 적힌 술을 찾지 못했어요. 다른 음식 이름으로 찾아보세요.";
  static String pairingResult(String food, int total) => "'$food' 에 어울리는 술 $total가지";
  static const pairingNote = '직접 언급 = 소개 글에 그 음식이 나온 술 · 그 밖에는 같은 갈래(해산물, 돼지고기 …)의 음식이 소개 글에 나온 술입니다.';
  static const pairingNoteAi =
      'AI 추천 = AI 가 술 40가지의 소개 글을 읽고 고른 술(설명은 AI 가 쓴 글이라 틀릴 수 있어요) · 그 뒤는 소개 글에 그 음식이나 같은 갈래 음식이 나온 술입니다.';

  static const tasteTitle = '나에게 맞는 제주 술';
  static const tasteLead = '세 가지만 고르면, 공공데이터 소개 글을 읽고 내 취향에 가장 잘 맞는 술 3가지를 골라 드립니다.';
  static const tasteQuestions = [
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
  static const tasteButton = '추천 받기';
  static const tasteReset = '다시 고르기';
  static const tasteNeedAll = '세 가지를 모두 고르면 추천을 받을 수 있어요.';
  static const tasteLoading = '취향에 맞는 술을 고르는 중이에요…';
  static const tasteEmpty = '고른 취향에 맞는 술을 찾지 못했어요. 다른 답으로 골라 보세요.';
  static String tasteResult(int total) => '내 취향에 맞는 제주 술 $total가지';
  static const tasteNote = '도수 범위 · 소개 글에 나온 맛 낱말 · 재료로 점수를 매겨 가장 높은 3가지를 보여 줍니다.';

  // 경험하기 탭
  static const visitTitle = '경험하기';
  static const visitLead = '제주에서 실제로 운영 중인 술 빚기 · 증류 체험';
  static String visitCount(int items, int places) => '체험 $items가지 · $places곳';
  static String visitChecked(String date) => '공식 안내 확인 $date';
  static const visitSource = '공식 안내 보기 →';
  static const visitNotice =
      '요금 · 시간 · 운영 여부는 바뀔 수 있습니다. 가기 전에 각 곳의 공식 안내나 전화로 꼭 확인하고 예약하세요. 양조장 견학은 첫 화면의 지도에서 찾을 수 있습니다.';

  // 술 카드
  static const soolNoIntro = '원본 데이터에 소개 글이 없습니다.';
  static const soolAwards = '수상';
  static const soolMore = '자세히 보기';
  static String shelfMore(int shown, int total) => '더 보기 ($shown / $total)';
  static const sheetClose = '닫기';
  static const soolEmpty = '이 갈래의 술은 아직 목록에 없어요.';
  static const soolLoading = '제주의 술을 불러오는 중이에요…';
  static const soolRetry = '다시 불러오기';

  // 즐겨찾기(이 기기에만 저장)
  static String favoriteChip(int count) => '♥ 즐겨찾기 $count';
  static String favoriteAdd(String name) => '$name 즐겨찾기에 넣기';
  static String favoriteRemove(String name) => '$name 즐겨찾기에서 빼기';
  static const favoriteMark = '즐겨찾기한 술';
  static const favoriteEmpty = '아직 즐겨찾기한 술이 없어요. 술 카드의 ♡ 를 누르면 여기에 모입니다.';
  static const favoriteNote = '즐겨찾기는 이 기기에만 저장됩니다.';

  // 나이 확인
  static const ageQuestion = '만 19세 이상이신가요?';
  static const ageBody = '이 앱은 술을 다룹니다. 만 19세 이상만 볼 수 있습니다.';
  static const ageYes = '네, 만 19세 이상입니다';
  static const ageNo = '아니요';
  static const ageDeclinedTitle = '만 19세 이상만 볼 수 있어요';
  static const ageDeclinedBody = '이 앱은 전통주를 소개하는 곳이라, 만 19세 미만은 들어올 수 없습니다.';
  static const ageRetry = '잘못 눌렀어요, 다시 답하기';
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
