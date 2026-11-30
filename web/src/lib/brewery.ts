// 탐라아라길 양조장 소개의 임시 데이터.
// 내용은 main 브랜치의 기업 과제 샘플(api/data/topic_local.json)에서 옮겼고,
// 그 샘플은 회사의 과제 소개 영상(2026년 11월)에 나온 것만 적은 것입니다.
// 도수 · 원료 · 산지 · 판매처 · 방문과 체험은 영상에 없어서 적지 않습니다. 회사에 확인한 뒤에만 더합니다.

export type FlowerSpirit = {
  name: string; // 꽃술 이름
  flower: string; // 꽃 이름
  months: number[]; // 꽃이 피는 달(대략). 해를 넘기면 12, 1, 2 처럼 이어서 적습니다.
  color: string; // 꽃 빛깔(그림 점 색)
};

export const COMPANY = {
  name: "탐라아라길 양조장",
  where: "제주시 구좌읍",
  nameStory: "제주의 옛 이름 '탐라'와 전통 증류소주 '아락'을 합친 이름입니다.",
  history: [
    { when: "2017년", what: "'제주본초'라는 이름으로 전통주를 빚기 시작했습니다." },
    { when: "2026년 4월", what: "그 유산을 이어 탐라아라길 농업회사법인(주)으로 다시 출발했습니다." },
    { when: "지금", what: "전통주와 함께 제주의 농산물과 특산품을 알리고 유통합니다." },
  ],
  source: "탐라아라길 양조장의 과제 소개 영상 (2026년 11월)",
};

export const FLOWER_SPIRITS: FlowerSpirit[] = [
  { name: "동백꽃", flower: "동백", months: [12, 1, 2, 3], color: "#c2453a" },
  { name: "유채꽃", flower: "유채", months: [3, 4], color: "#e6c84a" },
  { name: "메밀꽃", flower: "메밀꽃", months: [5, 6, 9, 10], color: "#efe9dd" },
];

/** 음식과 함께 즐기도록 만든 술 네 가지. 영상에는 이름만 나와서 이름만 둡니다. */
export const PAIRING_SPIRITS = ["흑돈주", "어우야", "주작", "바다유"];

/**
 * 피는 달 목록을 읽기 쉬운 글로 바꿉니다.
 * [12, 1, 2, 3] → "12월 ~ 3월", [5, 6, 9, 10] → "5월 ~ 6월 · 9월 ~ 10월", [7] → "7월"
 * 바로 다음 달(12 다음은 1)이면 한 묶음으로 잇고, 건너뛰면 새 묶음을 시작합니다.
 */
export function formatMonths(months: number[]): string {
  if (months.length === 0) return "";
  const groups: number[][] = [];
  for (const m of months) {
    const last = groups[groups.length - 1];
    if (last && m === (last[last.length - 1] % 12) + 1) last.push(m);
    else groups.push([m]);
  }
  return groups
    .map((g) => (g.length === 1 ? `${g[0]}월` : `${g[0]}월 ~ ${g[g.length - 1]}월`))
    .join(" · ");
}
