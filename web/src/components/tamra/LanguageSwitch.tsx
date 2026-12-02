"use client";
// 언어 고르기(한국어 | EN). 두 칸 중 지금 언어를 감귤빛으로 채웁니다.
// 머리글 맨 오른쪽과 나이 확인 창에 함께 둡니다 — 외국인 방문객이 들어오기 전에 바꿀 수 있도록.
import { setLang, useLang, useText } from "@/hooks/useLang";
import { LANG_OPTIONS } from "@/lib/brand";

export function LanguageSwitch() {
  const lang = useLang();
  const t = useText();
  return (
    <div role="group" aria-label={t.langLabel} className="inline-flex shrink-0 gap-1 rounded-pill border border-night-line p-1">
      {LANG_OPTIONS.map((o) => {
        const on = o.value === lang;
        return (
          <button
            key={o.value}
            type="button"
            lang={o.value}
            aria-pressed={on}
            onClick={() => setLang(o.value)}
            className={`inline-flex min-h-11 min-w-11 items-center justify-center rounded-pill px-3 text-sm font-semibold transition-colors ${
              on ? "bg-amber text-night" : "text-ivory hover:text-amber"
            }`}
          >
            {o.label}
          </button>
        );
      })}
    </div>
  );
}
