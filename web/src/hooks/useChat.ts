"use client";
// 술 안내 챗봇: 대화 목록 · 답 기다리는 중 · 오류 · AI 남은 횟수를 들고, 보내기를 누르면 서버(POST /sools/chat)에 묻습니다.
// 화면(ChatBot)은 이 훅만 쓰고 fetch 는 모릅니다.
import { useCallback, useRef, useState } from "react";
import { errorMessage, postChat } from "@/lib/api";
import { historyForServer, normalizeChatText, type ChatMessage } from "@/lib/chat";
import type { AiQuota } from "@/lib/sool";
import { readAiKey, readDeviceId } from "./useAiKey";
import { useLang } from "./useLang";

export function useChat() {
  const lang = useLang();
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<unknown>(null);
  const [quota, setQuota] = useState<AiQuota | null>(null);
  // 창을 닫았다 열거나 새 대화를 시작한 뒤 늦게 온 답은 버리려고 번호를 셉니다.
  const turn = useRef(0);

  const ask = useCallback(
    (history: ChatMessage[]) => {
      const mine = ++turn.current;
      setLoading(true);
      setError(null);
      postChat(historyForServer(history), lang, { deviceId: readDeviceId(), apiKey: readAiKey() })
        .then((data) => {
          if (mine !== turn.current) return;
          setMessages([...history, { role: "bot", text: data.reply, sools: data.sools }]);
          setQuota(data.quota ?? null);
        })
        .catch((e) => mine === turn.current && setError(e))
        .finally(() => mine === turn.current && setLoading(false));
    },
    [lang],
  );

  /** 질문을 대화에 더하고 묻습니다. 빈 글이거나 답을 기다리는 중이면 아무것도 하지 않고 false. */
  const send = useCallback(
    (input: string) => {
      const text = normalizeChatText(input);
      if (!text || loading) return false;
      const history: ChatMessage[] = [...messages, { role: "user", text }];
      setMessages(history);
      ask(history);
      return true;
    },
    [ask, loading, messages],
  );

  /** 오류 뒤 · 키를 넣은 뒤: 마지막 질문을 다시 묻습니다(마지막 답이 있으면 그 답은 지우고). */
  const retry = useCallback(() => {
    const lastUser = messages.findLastIndex((m) => m.role === "user");
    if (lastUser < 0 || loading) return;
    const history = messages.slice(0, lastUser + 1);
    setMessages(history);
    ask(history);
  }, [ask, loading, messages]);

  const reset = useCallback(() => {
    turn.current += 1;
    setMessages([]);
    setLoading(false);
    setError(null);
  }, []);

  return { messages, loading, error: error ? errorMessage(error, lang) : null, quota, send, retry, reset };
}
