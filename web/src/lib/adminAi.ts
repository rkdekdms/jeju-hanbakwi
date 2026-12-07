// 관리자 AI 명령의 자료 모양과 순수 함수. 상태는 hooks/useAdminAi.ts, 화면은 AdminAi.tsx 가 맡습니다.
// 서버 규칙은 docs/api.md "관리자 AI 명령".

export type AiOp =
  | "sool_create" | "sool_update" | "sool_hide" | "sool_restore"
  | "place_create" | "place_update" | "place_hide" | "place_restore";

export type AiAction = { op: AiOp; target: string; label: string; fields: Record<string, unknown>; error: string };
export type AiPlan = { reply: string; actions: AiAction[] };
export type AiResult = { label: string; ok: boolean; detail: string };

const OP_LABEL: Record<AiOp, string> = {
  sool_create: "술 넣기", sool_update: "술 고치기", sool_hide: "술 숨기기", sool_restore: "술 되살리기",
  place_create: "체험 넣기", place_update: "체험 고치기", place_hide: "체험 숨기기", place_restore: "체험 되살리기",
};

export const opLabel = (op: AiOp) => OP_LABEL[op];

/** 바뀌는 칸을 "이름: 값" 한 줄들로. 긴 글은 줄여 보여 줍니다. */
export function fieldLines(fields: Record<string, unknown>): string[] {
  return Object.entries(fields).map(([key, value]) => {
    const text = typeof value === "string" ? value : JSON.stringify(value);
    return `${key}: ${text.length > 80 ? `${text.slice(0, 80)}…` : text}`;
  });
}

/** 반영할 수 있는(오류 없는) 일만 */
export const applicable = (actions: AiAction[]) => actions.filter((a) => !a.error);
