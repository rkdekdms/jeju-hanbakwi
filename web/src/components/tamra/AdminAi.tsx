"use client";
// 관리자 모드 > AI 비서: 말로 시키면(예: "고소리술 소개 정리해 줘") AI 가 할 일을 짜서 보여 주고, 확인을 눌러야 반영합니다.
// 불러오는 중 · 오류(키 없음 · 서버 꺼짐) · 결과를 따로 보여 줍니다. 서버 일은 hooks/useAdminAi → lib/api.ts.
import { useState, type FormEvent } from "react";
import { useAdminAi } from "@/hooks/useAdminAi";
import { applicable, fieldLines, opLabel } from "@/lib/adminAi";
import { ADMIN_AI } from "@/lib/brand";

export function AdminAi({ password, handle }: { password: string | null; handle: (error: unknown) => string }) {
  const ai = useAdminAi(password, handle);
  const [text, setText] = useState("");

  function submit(event: FormEvent) {
    event.preventDefault();
    ai.ask(text);
  }

  const ready = ai.plan ? applicable(ai.plan.actions) : [];
  return (
    <div className="space-y-5">
      <p className="text-ash">{ADMIN_AI.lead}</p>
      <form onSubmit={submit} className="space-y-3">
        <label htmlFor="admin-ai-text" className="block text-sm text-ivory-muted">
          {ADMIN_AI.label}
        </label>
        <textarea
          id="admin-ai-text"
          value={text}
          onChange={(e) => setText(e.target.value)}
          rows={4}
          maxLength={2000}
          placeholder={ADMIN_AI.placeholder}
          className="w-full rounded-soft border border-night-line bg-night p-4 text-ivory placeholder:text-ash focus:border-amber focus:outline-none"
        />
        <button
          type="submit"
          disabled={!text.trim() || ai.busy}
          className="min-h-11 rounded-pill bg-amber px-6 font-semibold text-night disabled:opacity-40"
        >
          {ai.busy && !ai.plan ? ADMIN_AI.thinking : ADMIN_AI.send}
        </button>
      </form>
      {ai.error && (
        <p className="text-amber" role="alert">
          {ai.error}
        </p>
      )}
      {ai.plan && (
        <div className="space-y-4 rounded-soft border border-night-line p-5">
          {ai.plan.reply && <p className="text-ivory">{ai.plan.reply}</p>}
          {ai.plan.actions.length === 0 ? (
            <p className="text-ash">{ADMIN_AI.nothing}</p>
          ) : (
            <ul className="space-y-3">
              {ai.plan.actions.map((a, i) => (
                <li key={i} className="rounded-soft border border-night-line px-4 py-3">
                  <p className="text-sm text-amber">{opLabel(a.op)}</p>
                  <p className="font-semibold text-ivory">{a.label}</p>
                  {fieldLines(a.fields).map((line) => (
                    <p key={line} className="break-words text-sm text-ash">
                      {line}
                    </p>
                  ))}
                  {a.error && <p className="text-sm text-amber">⚠ {a.error} (반영하지 않아요)</p>}
                </li>
              ))}
            </ul>
          )}
          <div className="flex gap-2">
            <button
              type="button"
              onClick={ai.apply}
              disabled={ready.length === 0 || ai.busy}
              className="min-h-11 rounded-pill bg-amber px-6 font-semibold text-night disabled:opacity-40"
            >
              {ai.busy ? ADMIN_AI.applying : ADMIN_AI.apply(ready.length)}
            </button>
            <button type="button" onClick={ai.discard} className="min-h-11 rounded-pill border border-night-line px-5 text-ivory hover:border-amber">
              {ADMIN_AI.discard}
            </button>
          </div>
        </div>
      )}
      {ai.results && (
        <ul className="space-y-1" aria-live="polite">
          {ai.results.map((r, i) => (
            <li key={i} className={r.ok ? "text-ivory" : "text-amber"}>
              {r.ok ? "✓" : "✗"} {r.label}
              {r.detail && ` — ${r.detail}`}
            </li>
          ))}
          <li className="text-sm text-ash">{ADMIN_AI.doneNote}</li>
        </ul>
      )}
    </div>
  );
}
