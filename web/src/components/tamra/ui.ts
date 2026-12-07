// 탐라아라길 화면에서 반복해서 쓰는 Tailwind 클래스 묶음. 어두운 바탕용입니다.

/** 머리글 · 본문 · 바닥글이 함께 쓰는 폭. 가운데에만 몰리지 않게 넓히되, 1536px 은 눈이 너무 오가 읽기 힘들어 1280px 로 둡니다. */
export const pageWidth = "mx-auto w-full max-w-7xl px-4 md:px-8 xl:px-12";

/** 재료 칩. selected 면 감귤빛으로 채워집니다. 누르기 쉽게 높이 44px 이상. */
export function nightChip(selected: boolean) {
  return `inline-flex min-h-11 shrink-0 items-center whitespace-nowrap rounded-pill border px-4 text-sm transition-colors sm:px-5 ${
    selected
      ? "border-amber bg-amber text-night"
      : "border-night-line text-ivory hover:border-amber"
  }`;
}

/** 지도 위 거르기 칩. 휴대폰: 테두리 없는 글자 탭(고르면 감귤빛 글자 + 밑줄) / 넓은 화면: nightChip 과 같은 알약. */
export function filterChip(selected: boolean) {
  return `inline-flex min-h-11 shrink-0 items-center gap-1 whitespace-nowrap border-b-2 px-1 text-[15px] font-semibold transition-colors sm:rounded-pill sm:border sm:px-5 sm:text-sm sm:font-normal ${
    selected
      ? "border-amber text-amber sm:bg-amber sm:text-night"
      : "border-transparent text-ash hover:text-ivory sm:border-night-line sm:text-ivory sm:hover:border-amber"
  }`;
}

/** 불러오는 중 · 오류 · 결과 없음 안내 상자 */
export const notice = "rounded-soft border border-night-line px-6 py-12 text-center text-ash";

/** 칸 머리(제목 + 한 줄 설명 + 아래 선) */
export const sectionHead = "flex flex-wrap items-end justify-between gap-4 border-b border-night-line pb-6";

/** 맨 위 메뉴 한 칸. 지금 보고 있는 화면은 감귤빛으로 채워 어디에 있는지 바로 보이게 합니다. */
export function navItem(current: boolean) {
  // 휴대폰에서는 로고 옆 한 줄에 들어가도록 글과 좌우 여백을 줄입니다(누르는 높이 44px 는 그대로).
  return `inline-flex min-h-11 items-center whitespace-nowrap rounded-pill px-2.5 text-sm font-semibold transition-colors sm:px-5 sm:text-base ${
    current ? "bg-amber text-night" : "text-ivory hover:bg-night-raised hover:text-amber"
  }`;
}

/** 칸 제목(앱과 같은 글꼴, 굵게) */
export const sectionTitle = "font-title text-4xl font-bold";
