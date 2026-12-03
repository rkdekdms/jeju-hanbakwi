// 경험하기 탭의 임시 데이터: 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 "곳"별로 묶은 것.
// 웹 web/src/lib/experiences.ts 와 같은 내용입니다(각 곳의 공식 안내 · 농식품부 "찾아가는 양조장"을 옮겨 적고 확인한 날을 함께 적음).
// 같은 곳의 체험은 카드 하나에 모으고, 눌러 펼치면 프로그램 · 편의 정보를 보여 줍니다. 원문에 없는 정보는 비워 두고 그리지 않습니다.
// 서버로 옮기기 전까지는 웹과 앱 두 곳을 함께 고쳐야 합니다.

import 'app_lang.dart';
import 'experiences_en.dart';

/// 카드 사진.
/// - official: 업체 공식 홈페이지 사진(저작권이 업체에 있어 git 에 없고, 웹 public/images/official/ 에만 있음. 학습용)
/// - place: 위키미디어 공용 사진(CC 라이선스) — 저작자 · 라이선스 · 원본 링크를 꼭 보여 줍니다.
/// - product: 그 양조장 술의 누끼 상품 사진(더술닷컴, git 에 없음)
class ExperiencePhoto {
  const ExperiencePhoto({
    required this.kind,
    required this.src,
    required this.alt,
    required this.credit,
    required this.license,
    required this.page,
  });
  final String kind; // official · place · product
  final String src; // 웹이 가진 경로
  final String alt;
  final String credit;
  final String license;
  final String page; // 원본 쪽 주소
}

/// 체험 프로그램 하나
class ExperienceProgram {
  const ExperienceProgram({
    required this.title,
    required this.what,
    required this.duration,
    required this.price,
    this.booking = '',
    this.contact = '',
  });
  final String title;
  final String what; // 무엇을 하나
  final String duration;
  final String price; // 원문 그대로
  final String booking; // 이 프로그램만의 예약 조건. 없으면 ''
  final String contact; // 이 프로그램만의 문의 전화(성읍마을처럼 체험마다 전화가 다른 곳). 없으면 ''
}

/// 편의 정보("찾아가는 양조장" 안내에 있는 곳만). 원문 그대로 적습니다.
class ExperienceAmenities {
  const ExperienceAmenities({
    required this.facilities,
    required this.kids,
    required this.sameDay,
    required this.accessible,
    required this.language,
  });
  final List<String> facilities; // 편의시설
  final String kids; // 키즈존
  final String sameDay; // 당일 예약
  final String accessible; // 장애인 편의시설
  final String language; // 외국어 안내
}

/// 체험을 운영하는 곳 하나 = 카드 하나
class ExperiencePlace {
  const ExperiencePlace({
    required this.name,
    required this.area,
    required this.kinds,
    required this.intro,
    required this.address,
    required this.contact,
    required this.booking,
    required this.homepage,
    required this.instagram,
    required this.source,
    required this.photo,
    required this.programs,
    this.amenities,
  });
  final String name;
  final String area;
  final List<String> kinds; // 무슨 체험을 하는지 짧게(카드 앞면 꼬리표)
  final String intro; // 없으면 ''
  final String address; // 원문에 없으면 ''
  final String contact; // 대표 문의 전화. 체험마다 다르면 '' (프로그램 쪽에 적음)
  final String booking;
  final String homepage; // 없으면 ''
  final String instagram; // 없으면 ''
  final String source; // 프로그램 · 요금을 옮긴 원문 주소
  final ExperiencePhoto photo;
  final List<ExperienceProgram> programs;
  final ExperienceAmenities? amenities; // 원문에 없으면 null
}

/// 원문을 확인한 날. 바꾸면 화면의 "확인한 날"도 바뀝니다.
const experiencesChecked = '2026-12-03';

const seongeupSource = 'https://www.jeju.go.kr/seongeup/program/info.htm';
const gosoriSource = 'https://thesooltourism.com/brewery/list/detail.do?seq=B0000141';
const gottbattSource = 'https://www.jejugottbatt.com/classinfo';
const saemjuSource = 'https://thesooltourism.com/brewery/list/detail.do?seq=B0000144';

const experiencePlaces = [
  ExperiencePlace(
    name: '성읍민속마을 체험공방',
    area: '서귀포시 표선면',
    kinds: ['오메기술 빚기', '고소리술 빚기', '누룩 만들기'],
    intro: '제주 민속마을 안 체험공방에서 제주 전통술을 빚습니다.',
    address: '',
    contact: '',
    booking: '사전 예약',
    homepage: '',
    instagram: '',
    source: seongeupSource,
    photo: ExperiencePhoto(
      kind: 'place',
      src: '/images/visit/seongeup.jpg',
      alt: '남쪽 성문 위에서 내려다본 성읍민속마을의 초가지붕들',
      credit: 'Trainholic',
      license: 'CC BY-SA 4.0',
      page: 'https://commons.wikimedia.org/wiki/File:Seongeup_Historic_Village.jpg',
    ),
    programs: [
      ExperienceProgram(
        title: '오메기술 빚기',
        what: '제주 좁쌀 술인 오메기술을 빚고 맛보며, 전통 누룩도 만들어 봅니다.',
        duration: '1~2시간',
        price: '30,000~50,000원',
        booking: '연중무휴 · 사전예약 필수',
        contact: '010-6640-1559',
      ),
      ExperienceProgram(
        title: '고소리술 빚기',
        what: '제주 증류주 고소리술을 빚고 맛보며, 전통 누룩과 손막걸리도 만들어 봅니다.',
        duration: '4시간',
        price: '25,000원 이내',
        booking: '사전예약제',
        contact: '010-8664-3276',
      ),
    ],
  ),
  ExperiencePlace(
    name: '제주고소리술익는집',
    area: '서귀포시 표선면',
    kinds: ['누룩 만들기', '쉰다리 빚기'],
    intro: '식품명인 제84호 · 제주 무형문화재 제11호 김희숙 명인과 전수자들이 제주 술을 옛 방식으로 빚는 곳입니다.',
    address: '서귀포시 표선면 중산간동로 4726',
    contact: '064-787-5046',
    booking: '2~50명 · 휴무는 그때그때 달라 미리 문의',
    homepage: 'https://www.jejugosorisul.com/index.php',
    instagram: 'https://www.instagram.com/jeju_island_brewery/',
    source: gosoriSource,
    photo: ExperiencePhoto(
      kind: 'official',
      src: '/images/official/gosori-place.png',
      alt: '제주고소리술익는집 마당의 고소리(소줏고리) 모양 간판과 돌담 너머 건물',
      credit: '찾아가는 양조장',
      license: '공식 사진(학습용)',
      page: 'https://thesooltourism.com/brewery/list/detail.do?seq=B0000141',
    ),
    programs: [
      ExperienceProgram(
        title: '누룩 만들기 & 쉰다리 빚기',
        what: '전통 방식으로 누룩 빚는 법을 식품명인에게 배웁니다.',
        duration: '1시간 20분',
        price: '40,000원',
      ),
    ],
    amenities: ExperienceAmenities(
      facilities: ['화장실', '와이파이', '카페', '에어컨', '금연'],
      kids: '입장 가능',
      sameDay: '불가능',
      accessible: '별도 시설 없음',
      language: '지원 불가',
    ),
  ),
  ExperiencePlace(
    name: '제주곶밭',
    area: '서귀포시 중문(상예동)',
    kinds: ['진 증류', '감귤 막걸리 빚기'],
    intro: '감귤밭 옆 양조장에서 제주 재료로 술을 내리고 빚습니다.',
    address: '서귀포시 일주서로 1262',
    contact: '064-739-1254',
    booking: '홈페이지 예약(당일 예약은 전화) · 화 · 수 휴무',
    homepage: 'https://www.jejugottbatt.com',
    instagram: '',
    source: gottbattSource,
    photo: ExperiencePhoto(
      kind: 'official',
      src: '/images/official/gottbatt-place.jpg',
      alt: '아치 창이 줄지어 난 붉은 벽돌 2층 건물, 제주곶밭 양조장',
      credit: '제주곶밭 공식 홈페이지',
      license: '공식 사진(학습용)',
      page: 'https://www.jejugottbatt.com/space',
    ),
    programs: [
      ExperienceProgram(
        title: '진(GIN) 증류 클래스',
        what: '제주 재료로 진을 직접 증류하고, 만든 진(375ml) 2병을 가져갑니다.',
        duration: '2시간 내외',
        price: '99,000원',
        booking: '상시',
      ),
      ExperienceProgram(
        title: '감귤 막걸리 빚기',
        what: '감귤 막걸리를 빚습니다. 천혜향 막걸리도 있습니다.',
        duration: '1시간 내외',
        price: '감귤 50,000원 · 천혜향 60,000원',
        booking: '감귤 철(겨울~봄)에만',
      ),
    ],
  ),
  ExperiencePlace(
    name: '제주샘주',
    area: '제주시 애월읍',
    kinds: ['쉰다리 만들기', '오메기떡 만들기', '고소리술 칵테일'],
    intro: '고소리술 · 오메기술을 화산 암반수와 제주 농산물로 빚는 양조장입니다.',
    address: '제주시 애월읍 애원로 283',
    contact: '064-799-4225',
    booking: '10~50명 · 체험은 평일 10~16시 · 휴무는 그때그때 달라 미리 문의',
    homepage: 'https://www.jejusaemju.co.kr',
    instagram: 'https://www.instagram.com/jejusaemju/',
    source: saemjuSource,
    photo: ExperiencePhoto(
      kind: 'official',
      src: '/images/official/saemju-place.png',
      alt: '돌담 옆에 선 "제주샘酒 찾아가는 양조장" 나무 간판과 작은 건물',
      credit: '찾아가는 양조장',
      license: '공식 사진(학습용)',
      page: 'https://thesooltourism.com/brewery/list/detail.do?seq=B0000144',
    ),
    programs: [
      ExperienceProgram(
        title: '쉰다리 만들기',
        what: '쉰 밥을 헹궈 누룩과 섞어 발효시키던 제주의 여름 음료 쉰다리를 만듭니다.',
        duration: '40분',
        price: '20,000원',
      ),
      ExperienceProgram(title: '오메기떡 만들기', what: '오메기술의 바탕이 되는 오메기떡을 직접 빚습니다.', duration: '40분', price: '20,000원'),
      ExperienceProgram(
        title: '칵테일 만들기',
        what: '제주샘주의 고소리술로 양조장 레시피를 따라 칵테일을 만들고 맛봅니다. (성인만)',
        duration: '1시간',
        price: '30,000원',
      ),
    ],
    amenities: ExperienceAmenities(
      facilities: ['주차장', '화장실', '흡연구역', '와이파이', '에어컨'],
      kids: '입장 가능',
      sameDay: '불가능',
      accessible: '휠체어 출입구',
      language: '지원 불가(통역사와 함께 오면 가능)',
    ),
  ),
];

/// 지금 화면 언어의 곳 목록(영어는 experiences_en.dart).
List<ExperiencePlace> experiencesOf(AppLang lang) => lang == AppLang.en ? experiencePlacesEn : experiencePlaces;

/// 프로그램을 모두 합친 수. 화면 위쪽 요약("체험 8가지 · 4곳")에 씁니다.
int programCount(List<ExperiencePlace> places) => places.fold(0, (sum, p) => sum + p.programs.length);

/// 전화 걸기 주소. "010-6640-1559" → "tel:01066401559"
String telUri(String contact) => 'tel:${contact.replaceAll(RegExp(r'[^0-9]'), '')}';
