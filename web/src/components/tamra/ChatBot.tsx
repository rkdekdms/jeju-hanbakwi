"use client";
// 술 안내 챗봇. 어느 화면에서나 오른쪽 아래 로고 단추로 열고 닫습니다(layout 에 한 번 둠).
// 답을 만드는 일은 서버(POST /sools/chat)가 하고, 화면은 대화 · 함께 온 술 · 기다리는 중 · 오류 · AI 남은 횟수만 그립니다.
import { useEffect, useRef, useState, type FormEvent } from "react";
import { useChat } from "@/hooks/useChat";
import { useLang } from "@/hooks/useLang";
import { MAX_CHAT_TEXT, normalizeChatText, type ChatMessage } from "@/lib/chat";
import { kindLabel, textFor } from "@/lib/lang";
import { formatSpec } from "@/lib/sool";
import { AiQuotaNote } from "./AiQuotaNote";
import { nightChip } from "./ui";

const bubble = "max-w-[85%] whitespace-pre-line rounded-soft px-4 py-3 text-sm leading-relaxed";

export function ChatBot() {
  const [open, setOpen] = useState(false);
  const [input, setInput] = useState("");
  const { messages, loading, error, quota, send, retry, reset } = useChat();
  const lang = useLang();
  const t = textFor(lang);
  const bottom = useRef<HTMLDivElement>(null);

  // 새 말이 오면 맨 아래로 내립니다.
  useEffect(() => {
    bottom.current?.scrollIntoView({ block: "end" });
  }, [messages, loading, error, open]);

  function submit(event: FormEvent) {
    event.preventDefault();
    if (send(input)) setInput("");
  }

  if (!open) {
    return (
      <button
        type="button"
        onClick={() => setOpen(true)}
        title={t.chatOpen}
        aria-label={t.chatOpen}
        className="fixed bottom-20 right-4 z-40 sm:bottom-4 flex size-14 items-center justify-center rounded-full bg-amber text-night shadow-lg transition-transform hover:scale-105 md:bottom-8 md:right-8"
      >
        {/* 글 대신 누구나 "채팅"으로 알아보는 말풍선 그림. 단추 이름("술 상담")은 aria-label 로 읽힙니다. */}
        <svg aria-hidden viewBox="0 0 24 24" className="size-7" fill="currentColor">
          <path d="M12 3C6.48 3 2 6.92 2 11.75c0 2.47 1.18 4.7 3.08 6.29L4.3 21.2a.6.6 0 0 0 .86.68l3.73-1.87c.98.27 2.02.42 3.11.42 5.52 0 10-3.92 10-8.75S17.52 3 12 3Z" />
          <circle cx="8" cy="11.75" r="1.25" className="fill-amber" />
          <circle cx="12" cy="11.75" r="1.25" className="fill-amber" />
          <circle cx="16" cy="11.75" r="1.25" className="fill-amber" />
        </svg>
      </button>
    );
  }

  return (
    <section
      role="dialog"
      aria-labelledby="chat-title"
      className="fixed inset-x-2 bottom-2 z-40 flex h-[min(40rem,calc(100dvh-1rem))] flex-col rounded-soft border border-night-line bg-night-card shadow-2xl sm:inset-x-auto sm:right-4 sm:w-[26rem] md:bottom-8 md:right-8"
    >
      <header className="flex items-center justify-between gap-2 border-b border-night-line px-5 py-3">
        <h2 id="chat-title" className="font-title text-lg font-bold">
          {t.chatTitle}
        </h2>
        <div className="flex gap-1">
          {messages.length > 0 && (
            <button type="button" className={`${nightChip(false)} !min-h-9 !px-3 !text-xs`} onClick={reset}>
              {t.chatReset}
            </button>
          )}
          <button
            type="button"
            aria-label={t.chatClose}
            onClick={() => setOpen(false)}
            className="inline-flex size-9 items-center justify-center rounded-pill text-xl text-ivory hover:bg-night-raised"
          >
            ×
          </button>
        </div>
      </header>

      <div className="flex-1 space-y-3 overflow-y-auto px-4 py-4" aria-live="polite">
        <p className={`${bubble} bg-night-raised text-ivory`}>{t.chatGreeting}</p>
        {messages.length === 0 && (
          <div className="flex flex-wrap gap-2">
            {t.chatExamples.map((example) => (
              <button key={example} type="button" className={`${nightChip(false)} !min-h-9 !text-xs`} onClick={() => send(example)}>
                {example}
              </button>
            ))}
          </div>
        )}

        {messages.map((message, i) => (
          <Message key={i} message={message} />
        ))}

        {loading && (
          <p className={`${bubble} bg-night-raised text-ash`} role="status">
            {t.chatLoading}
          </p>
        )}
        {error && (
          <div className="space-y-2" role="alert">
            <p className={`${bubble} border border-amber text-amber`}>{error}</p>
            <button type="button" className={`${nightChip(false)} !min-h-9 !text-xs`} onClick={retry}>
              {t.soolRetry}
            </button>
          </div>
        )}
        {quota && !loading && <AiQuotaNote quota={quota} onRetry={retry} freeText={t.chatFreeLeft} />}
        <div ref={bottom} />
      </div>

      <form onSubmit={submit} className="space-y-2 border-t border-night-line px-4 py-3">
        <div className="flex gap-2">
          <label htmlFor="chat-input" className="sr-only">
            {t.chatLabel}
          </label>
          <input
            id="chat-input"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            maxLength={MAX_CHAT_TEXT}
            placeholder={t.chatPlaceholder}
            autoComplete="off"
            className="min-h-11 w-full min-w-0 rounded-pill border border-night-line bg-night px-4 text-sm text-ivory placeholder:text-ash focus:border-amber focus:outline-none"
          />
          <button
            type="submit"
            disabled={!normalizeChatText(input) || loading}
            className="min-h-11 shrink-0 rounded-pill bg-amber px-5 text-sm font-semibold text-night disabled:opacity-40"
          >
            {t.chatSend}
          </button>
        </div>
        <p className="text-xs text-ash">{t.chatNotice}</p>
      </form>
    </section>
  );
}

/** 대화 한 줄. 사용자 말은 오른쪽 감귤빛, 챗봇 말은 왼쪽 + 함께 온 술 목록. */
function Message({ message }: { message: ChatMessage }) {
  const lang = useLang();
  const t = textFor(lang);
  if (message.role === "user") {
    return <p className={`${bubble} ml-auto bg-amber text-night`}>{message.text}</p>;
  }
  return (
    <div className="space-y-2">
      <p className={`${bubble} bg-night-raised text-ivory`}>{message.text}</p>
      {message.sools && message.sools.length > 0 && (
        <ul className="space-y-2">
          {message.sools.map((sool) => (
            <li key={sool.id} className="rounded-soft border border-night-line px-4 py-2 text-sm">
              <p className="font-semibold text-amber">{sool.name}</p>
              <p className="text-xs text-ash">
                {[kindLabel(sool.kind, lang), formatSpec(sool.abv, sool.volume_ml, t.abv), sool.brewery].filter(Boolean).join(" · ")}
              </p>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
