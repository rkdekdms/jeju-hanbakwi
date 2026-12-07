// 술 안내 챗봇(POST /sools/chat)의 자료 모양과 순수 함수. 상태는 hooks/useChat.ts, 화면은 ChatBot.tsx 가 맡습니다.
import type { AiQuota, Sool } from "./sool";

/** 서버가 받는 글 길이 · 대화 개수(docs/api.md). 넘기면 422 라 화면에서 미리 자릅니다. */
export const MAX_CHAT_TEXT = 200;
export const MAX_CHAT_HISTORY = 10;

export type ChatRole = "user" | "bot";
/** 서버에 보내는 대화 한 줄 */
export type ChatLine = { role: ChatRole; text: string };
/** 화면에 그리는 대화 한 줄. 챗봇 답에는 함께 보여 줄 술이 붙을 수 있습니다. */
export type ChatMessage = ChatLine & { sools?: Sool[] };

export type SoolChatReply = { reply: string; mode: "ai" | "rule"; sools: Sool[]; quota?: AiQuota };

/** 입력을 다듬습니다: 앞뒤 빈칸 · 겹친 빈칸을 줄이고 200자까지. 빈 글이면 "" */
export function normalizeChatText(input: string): string {
  return input.trim().replace(/\s+/g, " ").slice(0, MAX_CHAT_TEXT).trim();
}

/**
 * 서버에 보낼 대화: 최근 10개까지, 술 카드는 빼고 글만. 맨 앞의 인사처럼 사용자 질문보다 먼저 나온 챗봇 말은 뺍니다
 * (AI 에 보내는 글을 짧게). 마지막은 사용자 질문이어야 서버가 받습니다.
 */
export function historyForServer(messages: ChatMessage[]): ChatLine[] {
  const recent = messages.slice(-MAX_CHAT_HISTORY).map(({ role, text }) => ({ role, text: text.slice(0, MAX_CHAT_TEXT) }));
  const firstUser = recent.findIndex((m) => m.role === "user");
  return firstUser < 0 ? [] : recent.slice(firstUser);
}
