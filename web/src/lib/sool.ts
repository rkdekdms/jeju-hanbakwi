// 제주의 술(공공데이터 전통주정보에서 정제한 제주 양조장 40건)의 모양과 계산 함수.
// 데이터는 서버(GET /sools)에서 받습니다. 원본은 supabase/data/jeju-sool-public.csv → DB(sools 테이블).
// 모양은 docs/api.md 의 Sool 과 같습니다.

export type Sool = {
  id: string;
  name: string;
  kind: string; // 원본의 주종 그대로 (예: "탁주(고도)")
  abv: number | null; // 알코올 도수(%)
  volume_ml: number | null;
  intro: string; // 제품 소개 (빈 글일 수 있음)
  feature: string; // 특징 · 어울리는 음식 (빈 글일 수 있음)
  brewery: string;
  address: string;
  homepage: string;
  awards: string[];
  lat: number | null; // 양조장 좌표(주소를 바꾼 대략 위치)
  lng: number | null;
  location_precision: string; // 건물 · 도로 · 동네
  image_url: string | null; // 웹의 상품 사진 경로. 파일이 이 PC 에 없을 수 있습니다.
  image_source_url: string | null; // 사진 출처(더술닷컴 상품 쪽)
};

/** 화면 아래에 보여 줄 데이터 출처 */
export type SoolSource = { name: string; url: string; version: string; license: string; picked: string };

export type SoolList = { items: Sool[]; total: number; source: SoolSource };

/**
 * 음식 궁합 추천 (GET /sools/pairing). score 3 = AI 추천, 2 = 소개 글에 그 음식이 나옴, 1 = 같은 음식 갈래.
 * by = 누가 골랐나("ai" | "rule"), mode = 이번 결과에 AI 추천이 들어갔는지.
 */
export type SoolPick = { sool: Sool; score: number; by: "ai" | "rule"; reason: string };
export type SoolPairing = { food: string; mode: "ai" | "rule"; families: string[]; items: SoolPick[]; total: number };

/** 카드에 붙일 이유 글. AI 가 고른 술은 앞에 "AI 추천"을 붙여 사람이 쓴 글과 구별합니다. */
export function pickNote(pick: SoolPick): string {
  return pick.by === "ai" ? `AI 추천 · ${pick.reason}` : pick.reason;
}

/** 취향 추천 (GET /sools/taste). 세 질문의 답과, 서버가 돌려주는 추천. */
export type Strength = "light" | "medium" | "strong";
export type Taste = "sweet" | "sour" | "bitter" | "clean";
export type Scent = "citrus" | "grain" | "herb" | "any";
export type TasteAnswers = { strength: Strength; taste: Taste; scent: Scent };
export type SoolTastePick = { sool: Sool; score: number; reasons: string[] };
export type SoolTasteResult = { items: SoolTastePick[]; total: number };

/** 답을 고르는 중인 상태(아직 안 고른 질문은 없음). 세 개를 다 골랐을 때만 완성된 답을 돌려줍니다. */
export function completeAnswers(picked: Partial<TasteAnswers>): TasteAnswers | null {
  const { strength, taste, scent } = picked;
  return strength && taste && scent ? { strength, taste, scent } : null;
}

/** 서버가 받는 음식 이름 길이(docs/api.md). 넘으면 서버가 422 를 돌려주므로 화면에서 먼저 자릅니다. */
export const MAX_FOOD_LENGTH = 30;

/**
 * 입력한 음식 이름을 서버에 보낼 모양으로 다듬습니다. 앞뒤 빈칸을 지우고, 가운데 여러 빈칸은 하나로, 30자까지.
 * 빈 값이면 "" — 화면은 이때 찾기를 하지 않습니다.
 */
export function normalizeFood(input: string): string {
  return input.trim().replace(/\s+/g, " ").slice(0, MAX_FOOD_LENGTH).trim();
}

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

/** 양조장 이름에서 회사 형태(농업회사법인 · 주식회사 · (주) …)를 떼어 짧게 보여 줍니다. */
export function shortBreweryName(name: string): string {
  const short = name.replace(/농업회사법인|주식회사|\(주\)|㈜/g, "").replace(/\s+/g, " ").trim();
  return short || name;
}

/** 지도 핀 하나 = 같은 좌표의 양조장 하나. 그 양조장의 술을 함께 담습니다. */
export type BreweryPin = {
  key: string;
  name: string;
  lat: number;
  lng: number;
  precision: string;
  address: string;
  sools: Sool[];
};

/**
 * 술 목록을 양조장(같은 좌표)별로 묶습니다. 좌표가 없는 술은 지도에 그릴 수 없어 뺍니다.
 * 이름은 묶인 술들의 양조장 이름 중 가장 짧은 것을 씁니다(같은 곳을 "시트러스" · "㈜시트러스" 처럼 다르게 적은 원본이 있어서).
 */
export function breweriesOf(sools: Sool[]): BreweryPin[] {
  const pins = new Map<string, BreweryPin>();
  for (const s of sools) {
    if (s.lat === null || s.lng === null) continue;
    const key = `${s.lat.toFixed(5)},${s.lng.toFixed(5)}`;
    const name = shortBreweryName(s.brewery);
    const pin = pins.get(key);
    if (pin) {
      pin.sools.push(s);
      if (name.length < pin.name.length) pin.name = name;
    } else {
      pins.set(key, { key, name, lat: s.lat, lng: s.lng, precision: s.location_precision, address: s.address, sools: [s] });
    }
  }
  return [...pins.values()];
}

/** 핀 하나로 거릅니다. 고르지 않으면(null) 전부. */
export function filterByBrewery(sools: Sool[], pin: BreweryPin | null): Sool[] {
  if (pin === null) return sools;
  const ids = new Set(pin.sools.map((s) => s.id));
  return sools.filter((s) => ids.has(s.id));
}

/** 휴대폰 진열장(3열)에서 처음 보여 줄 술 수와 "더 보기" 한 번에 늘릴 수. 3의 배수라 줄이 딱 맞습니다. */
export const SHELF_STEP = 9;

/** 넓은 화면(큰 카드 2~3열)에서 처음 보여 줄 수와 한 번에 늘릴 수. 2열 · 3열 모두 줄이 딱 맞는 6. */
export const GRID_STEP = 6;

/** "더 보기"를 눌렀을 때 보여 줄 수. 전체 수를 넘지 않습니다. */
export function nextShelfCount(current: number, total: number, step = SHELF_STEP): number {
  return Math.min(current + step, total);
}
