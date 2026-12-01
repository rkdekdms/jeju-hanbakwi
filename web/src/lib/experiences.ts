// 경험하기 화면(/visit)의 임시 데이터: 제주에서 실제로 운영 중인 술 빚기 · 증류 체험.
// 각 곳의 공식 안내 페이지(제주도청 성읍마을 · 양조장 홈페이지)에 적힌 그대로 옮겼고, 확인한 날을 함께 적습니다.
// 요금 · 시간은 바뀔 수 있어 화면에 "확인한 날"과 원문 링크를 꼭 보여 줍니다. 서버로 옮기기 전까지 여기서 고칩니다.

/**
 * 체험 카드 사진: 그 체험을 하는 양조장이 실제로 빚는 술의 누끼 상품 사진(더술닷컴).
 * 상품 사진은 저작권이 양조장에 있어 git 에 없고 각자 PC 에만 있습니다(api/tools/fetch_product_photos.py → cut_product_backgrounds.py).
 */
export type ExperiencePhoto = { src: string; alt: string; credit: string; license: string; page: string };

export type Experience = {
  title: string; // 체험 이름
  place: string; // 운영하는 곳
  area: string; // 지역(시 · 읍면)
  what: string; // 무엇을 하나
  duration: string; // 걸리는 시간
  price: string; // 요금(원문 그대로)
  booking: string; // 예약 방법 · 조건
  contact: string; // 문의 전화(원문 그대로)
  address: string; // 주소. 원문에 없으면 ""
  source: string; // 원문(공식 안내) 주소
  photo: ExperiencePhoto; // 카드 위 사진
};

/** 원문을 확인한 날. 바꾸면 화면의 "확인한 날"도 바뀝니다. */
export const EXPERIENCES_CHECKED = "2026-12-01";

export const EXPERIENCES: Experience[] = [
  {
    title: "오메기술 빚기",
    place: "성읍민속마을 체험공방",
    area: "서귀포시 표선면",
    what: "제주 좁쌀 술인 오메기술을 빚고 맛보며, 전통 누룩도 만들어 봅니다.",
    duration: "1~2시간",
    price: "30,000~50,000원",
    booking: "연중무휴 · 사전예약 필수",
    contact: "010-6640-1559",
    address: "",
    source: "https://www.jeju.go.kr/seongeup/program/info.htm",
    photo: {
      src: "/images/products/jeju-001.png",
      alt: "성읍민속마을 오메기술 (성읍 술다끄는집의 오메기술)",
      credit: "더술닷컴",
      license: "상품 사진",
      page: "https://thesool.com/front/find/M000000082/view.do?productId=PR00000337",
    },
  },
  {
    title: "고소리술 빚기",
    place: "성읍민속마을 체험공방",
    area: "서귀포시 표선면",
    what: "제주 증류주 고소리술을 빚고 맛보며, 전통 누룩과 손막걸리도 만들어 봅니다.",
    duration: "4시간",
    price: "25,000원 이내",
    booking: "사전예약제",
    contact: "010-8664-3276",
    address: "",
    source: "https://www.jeju.go.kr/seongeup/program/info.htm",
    photo: {
      src: "/images/products/jeju-011.png",
      alt: "제주술익는집 고소리술 (표선 제주고소리술익는집의 고소리술)",
      credit: "더술닷컴",
      license: "상품 사진",
      page: "https://thesool.com/front/find/M000000082/view.do?productId=PR00000560",
    },
  },
  {
    title: "진(GIN) 증류 클래스",
    place: "제주곶밭",
    area: "서귀포시 중문(상예동)",
    what: "제주 재료로 진을 직접 증류하고, 만든 진(375ml) 2병을 가져갑니다.",
    duration: "2시간 내외",
    price: "99,000원",
    booking: "상시 · 홈페이지 예약(당일 예약은 전화) · 화 · 수 휴무",
    contact: "064-739-1254",
    address: "서귀포시 일주서로 1262",
    source: "https://www.jejugottbatt.com/classinfo",
    photo: {
      src: "/images/products/jeju-026.png",
      alt: "제주곶밭 제주메밀 맑은술 (제주곶밭이 빚는 술)",
      credit: "더술닷컴",
      license: "상품 사진",
      page: "https://thesool.com/front/find/M000000082/view.do?productId=PR00001393",
    },
  },
  {
    title: "감귤 막걸리 빚기",
    place: "제주곶밭",
    area: "서귀포시 중문(상예동)",
    what: "감귤밭 옆 양조장에서 감귤 막걸리를 빚습니다. 천혜향 막걸리도 있습니다.",
    duration: "1시간 내외",
    price: "감귤 50,000원 · 천혜향 60,000원",
    booking: "감귤 철(겨울~봄)에만 · 홈페이지 예약 · 화 · 수 휴무",
    contact: "064-739-1254",
    address: "서귀포시 일주서로 1262",
    source: "https://www.jejugottbatt.com/classinfo",
    photo: {
      src: "/images/products/jeju-027.png",
      alt: "패치배치 만다린 (제주곶밭의 감귤 막걸리)",
      credit: "더술닷컴",
      license: "상품 사진",
      page: "https://thesool.com/front/find/M000000082/view.do?productId=PR00000929",
    },
  },
  {
    title: "쉰다리 · 고소리술 칵테일 체험",
    place: "제주샘주",
    area: "제주시 애월읍",
    what: "제주의 발효 음료 쉰다리를 만들거나, 고소리술로 칵테일을 만들어 봅니다. (칵테일은 성인만)",
    duration: "약 1시간",
    price: "1인 30,000원",
    booking: "최소 10인 이상 · 3일 전까지 홈페이지 예약",
    contact: "064-799-4225",
    address: "제주시 애월읍 애원로 283",
    source: "http://www.jejusaemju.co.kr/experience",
    photo: {
      src: "/images/products/jeju-029.png",
      alt: "고소리술 (제주샘주가 빚는 술, 칵테일 체험에 씀)",
      credit: "더술닷컴",
      license: "상품 사진",
      page: "https://thesool.com/front/find/M000000082/view.do?productId=PR00000998",
    },
  },
];

/** 체험을 운영하는 곳 목록(겹치지 않게, 처음 나온 순서). 화면 위쪽 요약에 씁니다. */
export function placesOf(experiences: Experience[]): string[] {
  return [...new Set(experiences.map((e) => e.place))];
}
