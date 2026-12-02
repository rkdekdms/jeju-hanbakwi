// 경험하기 탭의 임시 데이터: 제주에서 실제로 운영 중인 술 빚기 · 증류 체험.
// 웹 web/src/lib/experiences.ts 와 같은 내용입니다(각 곳의 공식 안내를 옮겨 적고 확인한 날을 함께 적음).
// 요금 · 시간은 바뀔 수 있어 화면에 "확인한 날"과 원문 링크를 꼭 보여 줍니다.
// 서버로 옮기기 전까지는 웹과 앱 두 곳을 함께 고쳐야 합니다.

import 'app_lang.dart';
import 'experiences_en.dart';

/// 체험 카드 사진.
/// - official: 업체 공식 홈페이지 사진(저작권이 업체에 있어 git 에 없고, 웹 public/images/official/ 에만 있음. 학습용)
/// - place: 위키미디어 공용 사진(CC 라이선스) — 저작자 · 라이선스 · 원본 링크를 꼭 보여 줍니다.
class ExperiencePhoto {
  const ExperiencePhoto({
    required this.kind,
    required this.src,
    required this.alt,
    required this.credit,
    required this.license,
    required this.page,
  });
  final String kind; // official · place
  final String src; // 웹이 가진 경로
  final String alt;
  final String credit;
  final String license;
  final String page; // 원본 쪽 주소
}

class Experience {
  const Experience({
    required this.title,
    required this.place,
    required this.area,
    required this.what,
    required this.duration,
    required this.price,
    required this.booking,
    required this.contact,
    required this.address,
    required this.source,
    required this.photo,
  });
  final String title; // 체험 이름
  final String place; // 운영하는 곳
  final String area; // 지역(시 · 읍면)
  final String what; // 무엇을 하나
  final String duration;
  final String price; // 원문 그대로
  final String booking; // 예약 방법 · 조건
  final String contact; // 문의 전화(원문 그대로)
  final String address; // 원문에 없으면 ""
  final String source; // 원문(공식 안내) 주소
  final ExperiencePhoto photo;
}

/// 원문을 확인한 날. 바꾸면 화면의 "확인한 날"도 바뀝니다.
const experiencesChecked = '2026-12-01';

const experiences = [
  Experience(
    title: '오메기술 빚기',
    place: '성읍민속마을 체험공방',
    area: '서귀포시 표선면',
    what: '제주 좁쌀 술인 오메기술을 빚고 맛보며, 전통 누룩도 만들어 봅니다.',
    duration: '1~2시간',
    price: '30,000~50,000원',
    booking: '연중무휴 · 사전예약 필수',
    contact: '010-6640-1559',
    address: '',
    source: 'https://www.jeju.go.kr/seongeup/program/info.htm',
    photo: ExperiencePhoto(
      kind: 'place',
      src: '/images/visit/omegi.jpg',
      alt: '오메기술을 빚으려고 좁쌀 반죽으로 만든 오메기떡을 가마솥에 삶는 모습',
      credit: 'Republic of Korea',
      license: 'CC BY-SA 2.0',
      page: 'https://commons.wikimedia.org/wiki/File:Omegi-tteok_preparation.jpg',
    ),
  ),
  Experience(
    title: '고소리술 빚기',
    place: '성읍민속마을 체험공방',
    area: '서귀포시 표선면',
    what: '제주 증류주 고소리술을 빚고 맛보며, 전통 누룩과 손막걸리도 만들어 봅니다.',
    duration: '4시간',
    price: '25,000원 이내',
    booking: '사전예약제',
    contact: '010-8664-3276',
    address: '',
    source: 'https://www.jeju.go.kr/seongeup/program/info.htm',
    photo: ExperiencePhoto(
      kind: 'place',
      src: '/images/visit/seongeup.jpg',
      alt: '남쪽 성문 위에서 내려다본 성읍민속마을의 초가지붕들',
      credit: 'Trainholic',
      license: 'CC BY-SA 4.0',
      page: 'https://commons.wikimedia.org/wiki/File:Seongeup_Historic_Village.jpg',
    ),
  ),
  Experience(
    title: '진(GIN) 증류 클래스',
    place: '제주곶밭',
    area: '서귀포시 중문(상예동)',
    what: '제주 재료로 진을 직접 증류하고, 만든 진(375ml) 2병을 가져갑니다.',
    duration: '2시간 내외',
    price: '99,000원',
    booking: '상시 · 홈페이지 예약(당일 예약은 전화) · 화 · 수 휴무',
    contact: '064-739-1254',
    address: '서귀포시 일주서로 1262',
    source: 'https://www.jejugottbatt.com/classinfo',
    photo: ExperiencePhoto(
      kind: 'official',
      src: '/images/official/gottbatt-gin.jpg',
      alt: '제주곶밭 진 증류 클래스에서 작은 구리 증류기로 진을 내리는 참가자들',
      credit: '제주곶밭 공식 홈페이지',
      license: '공식 사진(학습용)',
      page: 'https://www.jejugottbatt.com/classinfo',
    ),
  ),
  Experience(
    title: '감귤 막걸리 빚기',
    place: '제주곶밭',
    area: '서귀포시 중문(상예동)',
    what: '감귤밭 옆 양조장에서 감귤 막걸리를 빚습니다. 천혜향 막걸리도 있습니다.',
    duration: '1시간 내외',
    price: '감귤 50,000원 · 천혜향 60,000원',
    booking: '감귤 철(겨울~봄)에만 · 홈페이지 예약 · 화 · 수 휴무',
    contact: '064-739-1254',
    address: '서귀포시 일주서로 1262',
    source: 'https://www.jejugottbatt.com/classinfo',
    photo: ExperiencePhoto(
      kind: 'official',
      src: '/images/official/gottbatt-gyul.jpg',
      alt: '감귤나무 앞에서 천을 덮은 막걸리 항아리를 든 모습',
      credit: '제주곶밭 공식 홈페이지',
      license: '공식 사진(학습용)',
      page: 'https://www.jejugottbatt.com/classinfo',
    ),
  ),
  Experience(
    title: '쉰다리 · 고소리술 칵테일 체험',
    place: '제주샘주',
    area: '제주시 애월읍',
    what: '제주의 발효 음료 쉰다리를 만들거나, 고소리술로 칵테일을 만들어 봅니다. (칵테일은 성인만)',
    duration: '약 1시간',
    price: '1인 30,000원',
    booking: '최소 10인 이상 · 3일 전까지 홈페이지 예약',
    contact: '064-799-4225',
    address: '제주시 애월읍 애원로 283',
    source: 'http://www.jejusaemju.co.kr/experience',
    photo: ExperiencePhoto(
      kind: 'official',
      src: '/images/official/saemju-cocktail.jpg',
      alt: '제주샘주 칵테일 체험에서 얼음 잔에 고소리술 칵테일을 만드는 모습',
      credit: '제주샘주 공식 홈페이지',
      license: '공식 사진(학습용)',
      page: 'http://www.jejusaemju.co.kr/experience',
    ),
  ),
];

/// 지금 화면 언어의 체험 목록(영어는 experiences_en.dart).
List<Experience> experiencesOf(AppLang lang) => lang == AppLang.en ? experiencesEn : experiences;

/// 체험을 운영하는 곳 목록(겹치지 않게, 처음 나온 순서). 화면 위쪽 요약에 씁니다.
List<String> placesOf(List<Experience> items) => {for (final e in items) e.place}.toList();

/// 전화 걸기 주소. "010-6640-1559" → "tel:01066401559"
String telUri(String contact) => 'tel:${contact.replaceAll(RegExp(r'[^0-9]'), '')}';
