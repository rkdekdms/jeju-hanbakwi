// 탐라아라길 화면에서 반복해서 쓰는 Tailwind 클래스 묶음. 어두운 바탕용입니다.

/** 재료 칩. selected 면 감귤빛으로 채워집니다. 누르기 쉽게 높이 44px 이상. */
export function nightChip(selected: boolean) {
  return `inline-flex min-h-11 items-center rounded-pill border px-5 text-sm transition-colors ${
    selected
      ? "border-amber bg-amber text-night"
      : "border-night-line text-ivory hover:border-amber"
  }`;
}

/** 칸 머리(제목 + 한 줄 설명 + 아래 선) */
export const sectionHead = "flex flex-wrap items-end justify-between gap-4 border-b border-night-line pb-6";

/** 칸 제목(명조) */
export const sectionTitle = "font-serif text-4xl font-normal";
