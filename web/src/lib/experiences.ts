// 경험하기 화면(/visit)의 임시 데이터: 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 "곳"별로 묶은 것.
// 같은 곳의 체험은 카드 하나에 모으고(무슨 체험을 하는지 짧게), 카드를 누르면 그 곳의 자세히 보기(/visit/slug)에서 프로그램 · 편의 정보를 보여 줍니다.
// 각 곳의 공식 안내(제주도청 성읍마을 · 양조장 홈페이지 · 농식품부 "찾아가는 양조장" thesooltourism.com)에 적힌 그대로 옮겼고,
// 확인한 날을 함께 적습니다. 원문에 없는 정보(편의시설 등)는 비워 두고 화면에서 그리지 않습니다.
// 영어판(EXPERIENCE_PLACES_EN)은 같은 순서 · 같은 사실(요금 · 시간 · 전화 · 링크 · 사진)을 영어로만 옮긴 것입니다. 한쪽을 고치면 다른 쪽도 고칩니다.
import type { Lang } from "./lang";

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
  contact: string; // 이 프로그램만의 문의 전화(곳마다 하나면 ""). 성읍마을처럼 체험마다 전화가 다른 곳이 있어서 둡니다.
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
  slug: string; // 자세히 보기 주소(/visit/slug). 한국어 · 영어가 같음
  name: string; // 운영하는 곳
  area: string; // 지역(시 · 읍면)
  kinds: string[]; // 무슨 체험을 하는지 짧게(카드 앞면 꼬리표)
  intro: string; // 한 줄 소개. 없으면 ""
  address: string; // 주소. 원문에 없으면 ""
  contact: string; // 대표 문의 전화. 체험마다 다르면 "" (프로그램 쪽에 적음)
  booking: string; // 예약 조건 · 인원 · 휴무
  homepage: string; // 공식 홈페이지. 없으면 ""
  instagram: string; // 인스타그램. 없으면 ""
  source: string; // 프로그램 · 요금을 옮긴 원문 주소
  photo: ExperiencePhoto;
  programs: ExperienceProgram[];
  amenities: ExperienceAmenities | null; // 원문에 없으면 null
};

/** 원문을 확인한 날. 바꾸면 화면의 "확인한 날"도 바뀝니다. */
export const EXPERIENCES_CHECKED = "2026-12-03";

const SEONGEUP = "https://www.jeju.go.kr/seongeup/program/info.htm";
const GOSORI = "https://thesooltourism.com/brewery/list/detail.do?seq=B0000141";
const GOTTBATT = "https://www.jejugottbatt.com/classinfo";
const SAEMJU = "https://thesooltourism.com/brewery/list/detail.do?seq=B0000144";

export const EXPERIENCE_PLACES: ExperiencePlace[] = [
  {
    slug: "seongeup",
    name: "성읍민속마을 체험공방",
    area: "서귀포시 표선면",
    kinds: ["오메기술 빚기", "고소리술 빚기", "누룩 만들기"],
    intro: "제주 민속마을 안 체험공방에서 제주 전통술을 빚습니다.",
    address: "",
    contact: "",
    booking: "사전 예약",
    homepage: "",
    instagram: "",
    source: SEONGEUP,
    photo: {
      kind: "place",
      src: "/images/visit/seongeup.jpg",
      alt: "남쪽 성문 위에서 내려다본 성읍민속마을의 초가지붕들",
      credit: "Trainholic",
      license: "CC BY-SA 4.0",
      page: "https://commons.wikimedia.org/wiki/File:Seongeup_Historic_Village.jpg",
    },
    programs: [
      {
        title: "오메기술 빚기",
        what: "제주 좁쌀 술인 오메기술을 빚고 맛보며, 전통 누룩도 만들어 봅니다.",
        duration: "1~2시간",
        price: "30,000~50,000원",
        booking: "연중무휴 · 사전예약 필수",
        contact: "010-6640-1559",
      },
      {
        title: "고소리술 빚기",
        what: "제주 증류주 고소리술을 빚고 맛보며, 전통 누룩과 손막걸리도 만들어 봅니다.",
        duration: "4시간",
        price: "25,000원 이내",
        booking: "사전예약제",
        contact: "010-8664-3276",
      },
    ],
    amenities: null,
  },
  {
    slug: "gosori",
    name: "제주고소리술익는집",
    area: "서귀포시 표선면",
    kinds: ["누룩 만들기", "쉰다리 빚기"],
    intro: "식품명인 제84호 · 제주 무형문화재 제11호 김희숙 명인과 전수자들이 제주 술을 옛 방식으로 빚는 곳입니다.",
    address: "서귀포시 표선면 중산간동로 4726",
    contact: "064-787-5046",
    booking: "2~50명 · 휴무는 그때그때 달라 미리 문의",
    homepage: "https://www.jejugosorisul.com/index.php",
    instagram: "https://www.instagram.com/jeju_island_brewery/",
    source: GOSORI,
    photo: {
      kind: "official",
      src: "/images/official/gosori-place.png",
      alt: "제주고소리술익는집 마당의 고소리(소줏고리) 모양 간판과 돌담 너머 건물",
      credit: "찾아가는 양조장",
      license: "공식 사진(학습용)",
      page: "https://thesooltourism.com/brewery/list/detail.do?seq=B0000141",
    },
    programs: [
      {
        title: "누룩 만들기 & 쉰다리 빚기",
        what: "전통 방식으로 누룩 빚는 법을 식품명인에게 배웁니다.",
        duration: "1시간 20분",
        price: "40,000원",
        booking: "",
        contact: "",
      },
    ],
    amenities: {
      facilities: ["화장실", "와이파이", "카페", "에어컨", "금연"],
      kids: "입장 가능",
      sameDay: "불가능",
      accessible: "별도 시설 없음",
      language: "지원 불가",
    },
  },
  {
    slug: "gottbatt",
    name: "제주곶밭",
    area: "서귀포시 중문(상예동)",
    kinds: ["진 증류", "감귤 막걸리 빚기"],
    intro: "감귤밭 옆 양조장에서 제주 재료로 술을 내리고 빚습니다.",
    address: "서귀포시 일주서로 1262",
    contact: "064-739-1254",
    booking: "홈페이지 예약(당일 예약은 전화) · 화 · 수 휴무",
    homepage: "https://www.jejugottbatt.com",
    instagram: "",
    source: GOTTBATT,
    photo: {
      kind: "official",
      src: "/images/official/gottbatt-place.jpg",
      alt: "아치 창이 줄지어 난 붉은 벽돌 2층 건물, 제주곶밭 양조장",
      credit: "제주곶밭 공식 홈페이지",
      license: "공식 사진(학습용)",
      page: "https://www.jejugottbatt.com/space",
    },
    programs: [
      {
        title: "진(GIN) 증류 클래스",
        what: "제주 재료로 진을 직접 증류하고, 만든 진(375ml) 2병을 가져갑니다.",
        duration: "2시간 내외",
        price: "99,000원",
        booking: "상시",
        contact: "",
      },
      {
        title: "감귤 막걸리 빚기",
        what: "감귤 막걸리를 빚습니다. 천혜향 막걸리도 있습니다.",
        duration: "1시간 내외",
        price: "감귤 50,000원 · 천혜향 60,000원",
        booking: "감귤 철(겨울~봄)에만",
        contact: "",
      },
    ],
    amenities: null,
  },
  {
    slug: "saemju",
    name: "제주샘주",
    area: "제주시 애월읍",
    kinds: ["쉰다리 만들기", "오메기떡 만들기", "고소리술 칵테일"],
    intro: "고소리술 · 오메기술을 화산 암반수와 제주 농산물로 빚는 양조장입니다.",
    address: "제주시 애월읍 애원로 283",
    contact: "064-799-4225",
    booking: "10~50명 · 체험은 평일 10~16시 · 휴무는 그때그때 달라 미리 문의",
    homepage: "https://www.jejusaemju.co.kr",
    instagram: "https://www.instagram.com/jejusaemju/",
    source: SAEMJU,
    photo: {
      kind: "official",
      src: "/images/official/saemju-place.png",
      alt: "돌담 옆에 선 \"제주샘酒 찾아가는 양조장\" 나무 간판과 작은 건물",
      credit: "찾아가는 양조장",
      license: "공식 사진(학습용)",
      page: "https://thesooltourism.com/brewery/list/detail.do?seq=B0000144",
    },
    programs: [
      {
        title: "쉰다리 만들기",
        what: "쉰 밥을 헹궈 누룩과 섞어 발효시키던 제주의 여름 음료 쉰다리를 만듭니다.",
        duration: "40분",
        price: "20,000원",
        booking: "",
        contact: "",
      },
      {
        title: "오메기떡 만들기",
        what: "오메기술의 바탕이 되는 오메기떡을 직접 빚습니다.",
        duration: "40분",
        price: "20,000원",
        booking: "",
        contact: "",
      },
      {
        title: "칵테일 만들기",
        what: "제주샘주의 고소리술로 양조장 레시피를 따라 칵테일을 만들고 맛봅니다. (성인만)",
        duration: "1시간",
        price: "30,000원",
        booking: "",
        contact: "",
      },
    ],
    amenities: {
      facilities: ["주차장", "화장실", "흡연구역", "와이파이", "에어컨"],
      kids: "입장 가능",
      sameDay: "불가능",
      accessible: "휠체어 출입구",
      language: "지원 불가(통역사와 함께 오면 가능)",
    },
  },
];

// 영어 화면용. 이름 · 설명만 옮기고, 숫자 · 전화 · 링크 · 사진 파일은 한국어판과 똑같이 둡니다(테스트가 확인).
export const EXPERIENCE_PLACES_EN: ExperiencePlace[] = [
  {
    slug: "seongeup",
    name: "Seongeup Folk Village workshop",
    area: "Pyoseon-myeon, Seogwipo",
    kinds: ["Brewing Omegi-sul", "Brewing Gosori-sul", "Making nuruk"],
    intro: "Brew Jeju's traditional liquors at a workshop inside the folk village.",
    address: "",
    contact: "",
    booking: "Reservation required",
    homepage: "",
    instagram: "",
    source: SEONGEUP,
    photo: {
      kind: "place",
      src: "/images/visit/seongeup.jpg",
      alt: "Thatched roofs of Seongeup Folk Village seen from the south gate",
      credit: "Trainholic",
      license: "CC BY-SA 4.0",
      page: "https://commons.wikimedia.org/wiki/File:Seongeup_Historic_Village.jpg",
    },
    programs: [
      {
        title: "Brewing Omegi-sul",
        what: "Brew and taste Omegi-sul, Jeju's millet liquor, and make traditional nuruk (fermentation starter).",
        duration: "1–2 hours",
        price: "KRW 30,000–50,000",
        booking: "Open all year · reservation required",
        contact: "010-6640-1559",
      },
      {
        title: "Brewing Gosori-sul",
        what: "Brew and taste Gosori-sul, Jeju's distilled liquor, and make traditional nuruk and hand-made makgeolli.",
        duration: "4 hours",
        price: "Up to KRW 25,000",
        booking: "Reservation only",
        contact: "010-8664-3276",
      },
    ],
    amenities: null,
  },
  {
    slug: "gosori",
    name: "Jeju Gosorisul Ikneunjip",
    area: "Pyoseon-myeon, Seogwipo",
    kinds: ["Making nuruk", "Brewing swindari"],
    intro:
      "Master Kim Hee-suk (Korea Food Master No. 84, Jeju Intangible Cultural Heritage No. 11) and her apprentices brew Jeju liquor the old way.",
    address: "4726 Jungsangandong-ro, Pyoseon-myeon, Seogwipo",
    contact: "064-787-5046",
    booking: "2–50 people · closing days vary, ask ahead",
    homepage: "https://www.jejugosorisul.com/index.php",
    instagram: "https://www.instagram.com/jeju_island_brewery/",
    source: GOSORI,
    photo: {
      kind: "official",
      src: "/images/official/gosori-place.png",
      alt: "The gosori (still) shaped sign in the yard of Jeju Gosorisul Ikneunjip, with its buildings behind a stone wall",
      credit: "The Sool Tourism",
      license: "Official photo (for learning)",
      page: "https://thesooltourism.com/brewery/list/detail.do?seq=B0000141",
    },
    programs: [
      {
        title: "Making nuruk & brewing swindari",
        what: "Learn how to make nuruk the traditional way from a Korea Food Master.",
        duration: "1 hour 20 minutes",
        price: "KRW 40,000",
        booking: "",
        contact: "",
      },
    ],
    amenities: {
      facilities: ["Restroom", "Wi-Fi", "Café", "Air conditioning", "No smoking"],
      kids: "Welcome",
      sameDay: "Not available",
      accessible: "No special facilities",
      language: "Not available",
    },
  },
  {
    slug: "gottbatt",
    name: "Jeju Gottbatt",
    area: "Jungmun (Sangye-dong), Seogwipo",
    kinds: ["Distilling gin", "Brewing tangerine makgeolli"],
    intro: "A brewery next to a tangerine orchard that distills and brews with Jeju ingredients.",
    address: "1262 Iljuseo-ro, Seogwipo",
    contact: "064-739-1254",
    booking: "Book on the website (same day by phone) · closed Tue · Wed",
    homepage: "https://www.jejugottbatt.com",
    instagram: "",
    source: GOTTBATT,
    photo: {
      kind: "official",
      src: "/images/official/gottbatt-place.jpg",
      alt: "The two-story red-brick building with rows of arched windows that houses Jeju Gottbatt",
      credit: "Jeju Gottbatt official website",
      license: "Official photo (for learning)",
      page: "https://www.jejugottbatt.com/space",
    },
    programs: [
      {
        title: "Gin distilling class",
        what: "Distill your own gin from Jeju ingredients and take home two 375 ml bottles of it.",
        duration: "About 2 hours",
        price: "KRW 99,000",
        booking: "Year-round",
        contact: "",
      },
      {
        title: "Brewing tangerine makgeolli",
        what: "Brew tangerine makgeolli. A cheonhyehyang (citrus) version is also offered.",
        duration: "About 1 hour",
        price: "Tangerine KRW 50,000 · Cheonhyehyang KRW 60,000",
        booking: "Tangerine season only (winter–spring)",
        contact: "",
      },
    ],
    amenities: null,
  },
  {
    slug: "saemju",
    name: "Jeju Saemju",
    area: "Aewol-eup, Jeju City",
    kinds: ["Making swindari", "Making omegi rice cakes", "Gosori-sul cocktail"],
    intro: "A brewery that makes Gosori-sul and Omegi-sul with volcanic bedrock water and Jeju produce.",
    address: "283 Aewon-ro, Aewol-eup, Jeju City",
    contact: "064-799-4225",
    booking: "10–50 people · classes on weekdays 10–16 · closing days vary, ask ahead",
    homepage: "https://www.jejusaemju.co.kr",
    instagram: "https://www.instagram.com/jejusaemju/",
    source: SAEMJU,
    photo: {
      kind: "official",
      src: "/images/official/saemju-place.png",
      alt: "The wooden \"Jeju Saemju\" brewery sign and a small building beside a stone wall",
      credit: "The Sool Tourism",
      license: "Official photo (for learning)",
      page: "https://thesooltourism.com/brewery/list/detail.do?seq=B0000144",
    },
    programs: [
      {
        title: "Making swindari",
        what: "Make swindari, Jeju's summer drink once made by rinsing leftover rice and fermenting it with nuruk.",
        duration: "40 minutes",
        price: "KRW 20,000",
        booking: "",
        contact: "",
      },
      {
        title: "Making omegi rice cakes",
        what: "Shape omegi rice cakes, the base of Omegi-sul, by hand.",
        duration: "40 minutes",
        price: "KRW 20,000",
        booking: "",
        contact: "",
      },
      {
        title: "Cocktail making",
        what: "Make and taste a cocktail with Jeju Saemju's Gosori-sul following the brewery's recipe. (Adults only)",
        duration: "1 hour",
        price: "KRW 30,000",
        booking: "",
        contact: "",
      },
    ],
    amenities: {
      facilities: ["Parking", "Restroom", "Smoking area", "Wi-Fi", "Air conditioning"],
      kids: "Welcome",
      sameDay: "Not available",
      accessible: "Wheelchair entrance",
      language: "Not available (possible with your own interpreter)",
    },
  },
];

/** 언어에 맞는 곳 목록 */
export function experiencesFor(lang: Lang): ExperiencePlace[] {
  return lang === "en" ? EXPERIENCE_PLACES_EN : EXPERIENCE_PLACES;
}

/** 프로그램을 모두 합친 수. 화면 위쪽 요약("체험 8가지 · 4곳")에 씁니다. */
export function programCount(places: ExperiencePlace[]): number {
  return places.reduce((sum, p) => sum + p.programs.length, 0);
}

/** 자세히 보기 주소로 곳 하나를 찾습니다. 없으면 null(없는 주소 → 404). */
export function placeBySlug(places: ExperiencePlace[], slug: string): ExperiencePlace | null {
  return places.find((p) => p.slug === slug) ?? null;
}
