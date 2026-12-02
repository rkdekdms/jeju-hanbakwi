// 경험하기 화면(/visit)의 임시 데이터: 제주에서 실제로 운영 중인 술 빚기 · 증류 체험.
// 각 곳의 공식 안내 페이지(제주도청 성읍마을 · 양조장 홈페이지)에 적힌 그대로 옮겼고, 확인한 날을 함께 적습니다.
// 영어판(EXPERIENCES_EN)은 같은 순서 · 같은 사실(요금 · 시간 · 전화 · 링크 · 사진)을 영어로만 옮긴 것입니다. 한쪽을 고치면 다른 쪽도 고칩니다.
// 요금 · 시간은 바뀔 수 있어 화면에 "확인한 날"과 원문 링크를 꼭 보여 줍니다. 서버로 옮기기 전까지 여기서 고칩니다.

/**
 * 체험 카드 사진. 세 가지입니다.
 * - official: 그 체험을 하는 업체의 공식 홈페이지 사진. 저작권이 업체에 있어 git 에 없고 각자 PC 에만 있습니다(학습용).
 *   web/public/images/official/ 에 두며, 사진 위에 "사진 · ○○ 공식 홈페이지"와 원문 링크를 꼭 보여 줍니다.
 * - place: 체험을 보여 주는 무료 사진(위키미디어 공용, CC 라이선스). 저작자 · 라이선스 · 원본 링크를 꼭 보여 줍니다.
 * - product: 그 양조장이 빚는 술의 누끼 상품 사진(더술닷컴). 지금은 쓰지 않지만 사진을 바꿀 때를 위해 남겨 둡니다.
 *   상품 사진은 저작권이 양조장에 있어 git 에 없고 각자 PC 에만 있습니다(api/tools/fetch_product_photos.py → cut_product_backgrounds.py).
 */
import type { Lang } from "./lang";

export type ExperiencePhoto = {
  kind: "official" | "place" | "product";
  src: string;
  alt: string;
  credit: string; // 저작자(장소 사진) 또는 "더술닷컴"(상품 사진)
  license: string; // 예: "CC BY-SA 4.0", 상품 사진은 "상품 사진"
  page: string; // 원본 쪽 주소
};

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
      kind: "place",
      src: "/images/visit/omegi.jpg",
      alt: "오메기술을 빚으려고 좁쌀 반죽으로 만든 오메기떡을 가마솥에 삶는 모습",
      credit: "Republic of Korea",
      license: "CC BY-SA 2.0",
      page: "https://commons.wikimedia.org/wiki/File:Omegi-tteok_preparation.jpg",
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
      kind: "place",
      src: "/images/visit/seongeup.jpg",
      alt: "남쪽 성문 위에서 내려다본 성읍민속마을의 초가지붕들",
      credit: "Trainholic",
      license: "CC BY-SA 4.0",
      page: "https://commons.wikimedia.org/wiki/File:Seongeup_Historic_Village.jpg",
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
      kind: "official",
      src: "/images/official/gottbatt-gin.jpg",
      alt: "제주곶밭 진 증류 클래스에서 작은 구리 증류기로 진을 내리는 참가자들",
      credit: "제주곶밭 공식 홈페이지",
      license: "공식 사진(학습용)",
      page: "https://www.jejugottbatt.com/classinfo",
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
      kind: "official",
      src: "/images/official/gottbatt-gyul.jpg",
      alt: "감귤나무 앞에서 천을 덮은 막걸리 항아리를 든 모습",
      credit: "제주곶밭 공식 홈페이지",
      license: "공식 사진(학습용)",
      page: "https://www.jejugottbatt.com/classinfo",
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
      kind: "official",
      src: "/images/official/saemju-cocktail.jpg",
      alt: "제주샘주 칵테일 체험에서 얼음 잔에 고소리술 칵테일을 만드는 모습",
      credit: "제주샘주 공식 홈페이지",
      license: "공식 사진(학습용)",
      page: "http://www.jejusaemju.co.kr/experience",
    },
  },
];

// 영어 화면용. 이름 · 설명만 옮기고, 숫자 · 전화 · 링크 · 사진 파일은 한국어판과 똑같이 둡니다(테스트가 확인).
export const EXPERIENCES_EN: Experience[] = [
  {
    title: "Brewing Omegi-sul",
    place: "Seongeup Folk Village workshop",
    area: "Pyoseon-myeon, Seogwipo",
    what: "Brew and taste Omegi-sul, Jeju's millet liquor, and make traditional nuruk (fermentation starter).",
    duration: "1–2 hours",
    price: "KRW 30,000–50,000",
    booking: "Open all year · reservation required",
    contact: "010-6640-1559",
    address: "",
    source: "https://www.jeju.go.kr/seongeup/program/info.htm",
    photo: {
      kind: "place",
      src: "/images/visit/omegi.jpg",
      alt: "Omegi rice cakes made from millet dough being boiled in an iron cauldron to brew Omegi-sul",
      credit: "Republic of Korea",
      license: "CC BY-SA 2.0",
      page: "https://commons.wikimedia.org/wiki/File:Omegi-tteok_preparation.jpg",
    },
  },
  {
    title: "Brewing Gosori-sul",
    place: "Seongeup Folk Village workshop",
    area: "Pyoseon-myeon, Seogwipo",
    what: "Brew and taste Gosori-sul, Jeju's distilled liquor, and make traditional nuruk and hand-made makgeolli.",
    duration: "4 hours",
    price: "Up to KRW 25,000",
    booking: "Reservation only",
    contact: "010-8664-3276",
    address: "",
    source: "https://www.jeju.go.kr/seongeup/program/info.htm",
    photo: {
      kind: "place",
      src: "/images/visit/seongeup.jpg",
      alt: "Thatched roofs of Seongeup Folk Village seen from the south gate",
      credit: "Trainholic",
      license: "CC BY-SA 4.0",
      page: "https://commons.wikimedia.org/wiki/File:Seongeup_Historic_Village.jpg",
    },
  },
  {
    title: "Gin distilling class",
    place: "Jeju Gottbatt",
    area: "Jungmun (Sangye-dong), Seogwipo",
    what: "Distill your own gin from Jeju ingredients and take home two 375 ml bottles of it.",
    duration: "About 2 hours",
    price: "KRW 99,000",
    booking: "Year-round · book on the website (same day by phone) · closed Tue · Wed",
    contact: "064-739-1254",
    address: "1262 Iljuseo-ro, Seogwipo",
    source: "https://www.jejugottbatt.com/classinfo",
    photo: {
      kind: "official",
      src: "/images/official/gottbatt-gin.jpg",
      alt: "Participants of the Jeju Gottbatt gin class distilling gin with a small copper still",
      credit: "Jeju Gottbatt official website",
      license: "Official photo (for learning)",
      page: "https://www.jejugottbatt.com/classinfo",
    },
  },
  {
    title: "Brewing tangerine makgeolli",
    place: "Jeju Gottbatt",
    area: "Jungmun (Sangye-dong), Seogwipo",
    what: "Brew tangerine makgeolli at a brewery next to a tangerine orchard. A cheonhyehyang (citrus) version is also offered.",
    duration: "About 1 hour",
    price: "Tangerine KRW 50,000 · Cheonhyehyang KRW 60,000",
    booking: "Tangerine season only (winter–spring) · book on the website · closed Tue · Wed",
    contact: "064-739-1254",
    address: "1262 Iljuseo-ro, Seogwipo",
    source: "https://www.jejugottbatt.com/classinfo",
    photo: {
      kind: "official",
      src: "/images/official/gottbatt-gyul.jpg",
      alt: "Holding a cloth-covered makgeolli jar in front of a tangerine tree",
      credit: "Jeju Gottbatt official website",
      license: "Official photo (for learning)",
      page: "https://www.jejugottbatt.com/classinfo",
    },
  },
  {
    title: "Swindari · Gosori-sul cocktail class",
    place: "Jeju Saemju",
    area: "Aewol-eup, Jeju City",
    what: "Make swindari, Jeju's traditional fermented drink, or a cocktail with Gosori-sul. (Cocktails for adults only)",
    duration: "About 1 hour",
    price: "KRW 30,000 per person",
    booking: "Groups of 10 or more · book on the website at least 3 days ahead",
    contact: "064-799-4225",
    address: "283 Aewon-ro, Aewol-eup, Jeju City",
    source: "http://www.jejusaemju.co.kr/experience",
    photo: {
      kind: "official",
      src: "/images/official/saemju-cocktail.jpg",
      alt: "Making a Gosori-sul cocktail in an ice glass at the Jeju Saemju cocktail class",
      credit: "Jeju Saemju official website",
      license: "Official photo (for learning)",
      page: "http://www.jejusaemju.co.kr/experience",
    },
  },
];

/** 언어에 맞는 체험 목록 */
export function experiencesFor(lang: Lang): Experience[] {
  return lang === "en" ? EXPERIENCES_EN : EXPERIENCES;
}

/** 체험을 운영하는 곳 목록(겹치지 않게, 처음 나온 순서). 화면 위쪽 요약에 씁니다. */
export function placesOf(experiences: Experience[]): string[] {
  return [...new Set(experiences.map((e) => e.place))];
}
