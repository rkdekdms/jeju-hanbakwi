// 공공데이터(한국농수산식품유통공사_전통주정보)에서 고른 제주 술 20개와 계산 함수.
// 데이터는 src/data/jeju-sool.json 에 원본 글 그대로 두었습니다. 서버가 생기면 같은 모양의 주소로 옮깁니다.
import data from "@/data/jeju-sool.json";

export type Sool = {
  id: string;
  name: string;
  kind: string; // 원본의 주종 그대로 (예: "탁주(고도)")
  abv: number | null; // 알코올 도수(%)
  volumeMl: number | null;
  intro: string; // 제품 소개 (빈 글일 수 있음)
  feature: string; // 특징 · 어울리는 음식 (빈 글일 수 있음)
  brewery: string;
  address: string;
  homepage: string;
  awards: string[];
};

export const SOOL_SOURCE = data.source;
export const SOOLS: Sool[] = data.items;

/** 칩에 쓰는 큰 갈래. 원본 주종 "탁주(고도)"·"탁주(저도)"는 둘 다 "탁주"로 묶습니다. */
export const SOOL_GROUPS = ["탁주", "약주", "증류주", "과실주", "리큐르"] as const;
export type SoolGroup = (typeof SOOL_GROUPS)[number];

/** 원본 주종을 큰 갈래로 바꿉니다. 모르는 주종은 null. */
export function groupOf(kind: string): SoolGroup | null {
  return SOOL_GROUPS.find((g) => kind.startsWith(g)) ?? null;
}

/** 갈래로 거릅니다. 고르지 않으면(null) 전부 돌려줍니다. */
export function filterByGroup(sools: Sool[], group: SoolGroup | null): Sool[] {
  if (group === null) return sools;
  return sools.filter((s) => groupOf(s.kind) === group);
}

/** 도수와 용량을 한 줄로. 없는 값은 빼고, 둘 다 없으면 빈 글. 예: "40도 · 500ml" */
export function formatSpec(abv: number | null, volumeMl: number | null): string {
  const parts: string[] = [];
  if (abv !== null) parts.push(`${abv}도`);
  if (volumeMl !== null) parts.push(`${volumeMl}ml`);
  return parts.join(" · ");
}

/** 주소에서 "제주시" / "서귀포시"를 찾아 돌려줍니다. 원본 주소 쓰는 법이 제각각이라 글자만 봅니다. */
export function cityOf(address: string): "제주시" | "서귀포시" | "" {
  if (address.includes("서귀포")) return "서귀포시";
  if (address.includes("제주시")) return "제주시";
  return "";
}

/** 갈래별 사진. 상품 사진이 아니라 그 갈래를 보여 주는 무료 사진입니다(위키미디어 공용). */
export type GroupPhoto = { src: string; alt: string; credit: string; license: string; page: string };

export const GROUP_PHOTOS: Record<SoolGroup, GroupPhoto> = {
  탁주: {
    src: "/images/sool/takju.jpg",
    alt: "나무 탁자 위 잔에 담긴 뽀얀 막걸리",
    credit: "jinho kim",
    license: "CC0",
    page: "https://commons.wikimedia.org/wiki/File:Makgeolli_4.jpg",
  },
  약주: {
    src: "/images/sool/yakju.jpg",
    alt: "뚜껑을 덮은 커다란 옹기 항아리 두 개",
    credit: "14GTR",
    license: "CC0",
    page: "https://commons.wikimedia.org/wiki/File:Onggi_jars_from_Korea,_British_Museum_01.jpg",
  },
  증류주: {
    src: "/images/sool/soju.jpg",
    alt: "어두운 바탕에 줄지어 선 작은 유리 술잔",
    credit: "작자 미상",
    license: "퍼블릭 도메인",
    page: "https://commons.wikimedia.org/wiki/File:Kieliszki_Z%C4%85bkowice_1920_Model_1089_shot_glasses.jpg",
  },
  과실주: {
    src: "/images/sool/fruit.jpg",
    alt: "그릇에 담긴 귤",
    credit: "Daderot",
    license: "CC0",
    page: "https://commons.wikimedia.org/wiki/File:Tangerines_-_Massachusetts_-_DSC02904.jpg",
  },
  리큐르: {
    src: "/images/sool/liqueur.jpg",
    alt: "빗방울이 맺힌 붉은 동백꽃",
    credit: "Lucas Libre",
    license: "CC BY 4.0",
    page: "https://commons.wikimedia.org/wiki/File:Camellia_japonica_flower_with_raindrops_in_the_sun.jpg",
  },
};

/** 술 하나에 맞는 갈래 사진. 갈래를 모르면 약주(항아리) 사진을 씁니다. */
export function photoOf(sool: Sool): GroupPhoto {
  return GROUP_PHOTOS[groupOf(sool.kind) ?? "약주"];
}
