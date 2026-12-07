"use client";
// 음식 추천 결과 아래 · 챗봇 안: AI 추천을 몇 번 더 쓸 수 있는지, 무료를 다 썼으면 내 Gemini API 키를 넣는 칸.
// 규칙은 서버가 정하고(docs/api.md "AI 사용 횟수"), 키는 이 브라우저에만 저장합니다(hooks/useAiKey.ts).
import { useState, type FormEvent } from "react";
import { useAiKey } from "@/hooks/useAiKey";
import { useText } from "@/hooks/useLang";
import { AI_KEY_HELP_URL, isApiKeyShape, maskKey, quotaState } from "@/lib/aiKey";
import type { AiQuota } from "@/lib/sool";
import { nightChip } from "./ui";

// freeText: 남은 무료 횟수 글을 바꿀 때(챗봇은 "하루 N번"이라 음식 추천과 글이 다름)
type Props = { quota: AiQuota; onRetry: () => void; freeText?: (left: number, total: number) => string };

export function AiQuotaNote({ quota, onRetry, freeText }: Props) {
  const t = useText();
  const { key, save, clear } = useAiKey();
  const [input, setInput] = useState("");
  const [badShape, setBadShape] = useState(false);
  const state = quotaState(quota);
  const message = {
    free: (freeText ?? t.aiFreeLeft)(quota.free_left, quota.free_total),
    ownKey: t.aiOwnKey,
    used: t.aiUsed,
    limited: t.aiLimited,
    keyError: t.aiKeyError,
  }[state];
  // 무료가 남아 있고 키도 없으면 입력칸은 숨겨 화면을 짧게 둡니다.
  const showPanel = state !== "free" || !!key;

  function submit(event: FormEvent) {
    event.preventDefault();
    if (!isApiKeyShape(input) || !save(input)) {
      setBadShape(true);
      return;
    }
    setInput("");
    setBadShape(false);
    onRetry(); // 같은 음식을 내 키로 다시 찾습니다
  }

  return (
    <div className="space-y-3 text-sm">
      <p className={state === "keyError" ? "text-amber" : "text-ash"} role={state === "keyError" ? "alert" : undefined}>
        {message}
      </p>
      {showPanel && (
        <div className="space-y-3 rounded-soft border border-night-line bg-night-card p-5">
          <p className="font-semibold text-ivory">{t.aiKeyTitle}</p>
          {key ? (
            <div className="flex flex-wrap items-center gap-3">
              <span className="text-ivory-muted">{t.aiKeySaved(maskKey(key))}</span>
              <button type="button" className={`${nightChip(false)} !min-h-9 !px-3 !text-xs`} onClick={clear}>
                {t.aiKeyClear}
              </button>
            </div>
          ) : (
            <form onSubmit={submit} className="space-y-2">
              <label htmlFor="gemini-key" className="block text-ivory-muted">
                {t.aiKeyLabel}
              </label>
              <div className="flex gap-2">
                <input
                  id="gemini-key"
                  type="password"
                  value={input}
                  onChange={(e) => {
                    setInput(e.target.value);
                    setBadShape(false);
                  }}
                  placeholder={t.aiKeyPlaceholder}
                  autoComplete="off"
                  spellCheck={false}
                  className="min-h-11 w-full min-w-0 rounded-pill border border-night-line bg-night px-4 text-ivory placeholder:text-ash focus:border-amber focus:outline-none"
                />
                <button type="submit" disabled={!input.trim()} className="min-h-11 shrink-0 rounded-pill bg-amber px-5 font-semibold text-night disabled:opacity-40">
                  {t.aiKeySave}
                </button>
              </div>
              {badShape && (
                <p className="text-amber" role="alert">
                  {t.aiKeyBadShape}
                </p>
              )}
              <p className="text-ash">
                {t.aiKeyHelp}{" "}
                <a href={AI_KEY_HELP_URL} target="_blank" rel="noopener noreferrer" className="text-amber hover:underline">
                  {t.aiKeyHelpLink}
                </a>
              </p>
            </form>
          )}
          <p className="text-xs text-ash">{t.aiKeyPrivacy}</p>
        </div>
      )}
    </div>
  );
}
