// 경험하기 화면(/visit)의 자료 모양: 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 "곳"별로 묶은 것.
// 자료는 서버(GET /experiences, docs/api.md "경험하기")가 DB 에서 주고, 관리자 화면에서 고칩니다.
// 같은 곳의 체험은 카드 하나에 모으고, 카드를 누르면 그 곳의 자세히 보기(/visit/slug)에서 프로그램 · 편의 정보를 보여 줍니다.

/**
 * 카드 사진. 세 가지입니다.
 * - official: 그 곳의 공식 홈페이지 사진. 저작권이 업체에 있어 git 에 없고 각자 PC 에만 있습니다(학습용).
 *   web/public/images/official/ 에 두며, 사진 위에 "사진 · ○○ 공식 홈페이지"와 원문 링크를 꼭 보여 줍니다.
 * - place: 무료 사진(위키미디어 공용, CC 라이선스). 저작자 · 라이선스 · 원본 링크를 꼭 보여 줍니다.
 * - product: 그 양조장이 빚는 술의 누끼 상품 사진(더술닷컴). git 에 없고 각자 PC 에만 있습니다.
 */
export type ExperiencePhoto = {
  kind: "official" | "place" | "product";
  src: string;
  alt: string;
  credit: string; // 저작자(장소 사진) 또는 "더술닷컴"(상품 사진)
  license: string; // 예: "CC BY-SA 4.0", 상품 사진은 "상품 사진"
  page: string; // 원본 쪽 주소
};

/** 체험 프로그램 하나 */
export type ExperienceProgram = {
  title: string;
  what: string; // 무엇을 하나
  duration: string; // 걸리는 시간
  price: string; // 요금(원문 그대로)
  booking: string; // 이 프로그램만의 예약 조건. 없으면 ""
  contact: string; // 이 프로그램만의 문의 전화(곳마다 하나면 "")
};

/** 편의 정보("찾아가는 양조장" 안내에 있는 곳만). 원문 그대로 적습니다. */
export type ExperienceAmenities = {
  facilities: string[]; // 편의시설(주차장 · 화장실 …)
  kids: string; // 키즈존
  sameDay: string; // 당일 예약
  accessible: string; // 장애인 편의시설
  language: string; // 외국어 안내
};

/** 체험을 운영하는 곳 하나 = 카드 하나 */
export type ExperiencePlace = {
  slug: string; // 자세히 보기 주소(/visit/slug)
  name: string;
  area: string; // 지역(시 · 읍면)
  kinds: string[]; // 무슨 체험을 하는지 짧게(카드 앞면 꼬리표)
  intro: string;
  address: string;
  contact: string; // 대표 문의 전화. 체험마다 다르면 "" (프로그램 쪽에 적음)
  booking: string; // 예약 조건 · 인원 · 휴무
  homepage: string;
  instagram: string;
  source: string; // 프로그램 · 요금을 옮긴 원문 주소
  checked: string; // 원문을 확인한 날(YYYY-MM-DD)
  photo: ExperiencePhoto | null; // 관리자가 새로 넣은 곳은 사진이 없을 수 있음
  programs: ExperienceProgram[];
  amenities: ExperienceAmenities | null; // 원문에 없으면 null
};

/** GET /experiences 응답. checked 는 곳들 가운데 가장 최근에 확인한 날. */
export type ExperienceList = { items: ExperiencePlace[]; total: number; checked: string };

/** 프로그램을 모두 합친 수. 화면 위쪽 요약("체험 8가지 · 4곳")에 씁니다. */
export function programCount(places: ExperiencePlace[]): number {
  return places.reduce((sum, p) => sum + p.programs.length, 0);
}
