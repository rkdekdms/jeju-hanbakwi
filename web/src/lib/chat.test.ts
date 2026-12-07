import { describe, expect, it } from "vitest";
import { historyForServer, MAX_CHAT_HISTORY, MAX_CHAT_TEXT, normalizeChatText, type ChatMessage } from "./chat";

describe("normalizeChatText", () => {
  it("빈칸을 다듬고 200자까지 자른다", () => {
    expect(normalizeChatText("  고소리술   알려줘 ")).toBe("고소리술 알려줘");
    expect(normalizeChatText("   ")).toBe("");
    expect(normalizeChatText("가".repeat(300))).toHaveLength(MAX_CHAT_TEXT);
  });
});

describe("historyForServer", () => {
  it("앞의 인사(챗봇 말)는 빼고 술 카드 없이 글만 보낸다", () => {
    const messages: ChatMessage[] = [
      { role: "bot", text: "안녕하세요" },
      { role: "user", text: "고소리술?" },
      { role: "bot", text: "증류주예요", sools: [] },
      { role: "user", text: "회랑?" },
    ];
    expect(historyForServer(messages)).toEqual([
      { role: "user", text: "고소리술?" },
      { role: "bot", text: "증류주예요" },
      { role: "user", text: "회랑?" },
    ]);
  });

  it("최근 10개까지만, 맨 앞은 사용자 질문", () => {
    const many: ChatMessage[] = Array.from({ length: 15 }, (_, i) => ({ role: i % 2 ? "bot" : "user", text: `${i}` }));
    const sent = historyForServer(many);
    expect(sent.length).toBeLessThanOrEqual(MAX_CHAT_HISTORY);
    expect(sent[0].role).toBe("user");
    expect(sent.at(-1)?.text).toBe("14");
  });

  it("사용자 질문이 없으면 빈 목록", () => {
    expect(historyForServer([{ role: "bot", text: "안녕" }])).toEqual([]);
  });
});
