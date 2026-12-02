"use client";
// 언어 고르기: 지구본 + 지금 언어 + ⌄ 버튼 하나. 누르면 "한국어 / English" 목록이 열립니다.
// 두 칸을 늘 보여 주던 모양은 머리글이 복잡해 보여서, 버튼 하나로 줄였습니다(좁은 화면에서는 지구본만).
// 머리글 맨 오른쪽과 나이 확인 창에 함께 둡니다 — 외국인 방문객이 들어오기 전에 바꿀 수 있도록.
import { useEffect, useRef, useState } from "react";
import { setLang, useLang, useText } from "@/hooks/useLang";
import { LANG_OPTIONS } from "@/lib/brand";

export function LanguageSwitch() {
  const lang = useLang();
  const t = useText();
  const [open, setOpen] = useState(false);
  const box = useRef<HTMLDivElement>(null);
  const current = LANG_OPTIONS.find((o) => o.value === lang) ?? LANG_OPTIONS[0];

  // 목록 밖을 누르거나 Esc 를 누르면 닫습니다.
  useEffect(() => {
    if (!open) return;
    const onClick = (e: MouseEvent) => box.current?.contains(e.target as Node) || setOpen(false);
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen(false);
    document.addEventListener("mousedown", onClick);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onClick);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);

  return (
    <div ref={box} className="relative shrink-0">
      <button
        type="button"
        aria-haspopup="menu"
        aria-expanded={open}
        aria-label={`${t.langLabel}: ${current.label}`}
        onClick={() => setOpen((v) => !v)}
        className="inline-flex min-h-11 min-w-11 items-center justify-center gap-1.5 rounded-pill border border-night-line px-3 text-sm font-semibold text-ivory transition-colors hover:border-amber"
      >
        <GlobeIcon />
        <span className="hidden sm:inline">{current.label}</span>
        <svg aria-hidden="true" viewBox="0 0 24 24" className="hidden h-4 w-4 sm:block" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="m6 9 6 6 6-6" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
      </button>

      {open && (
        <ul role="menu" className="absolute right-0 z-[1100] mt-2 min-w-36 overflow-hidden rounded-soft border border-night-line bg-night-card py-1 shadow-lg">
          {LANG_OPTIONS.map((o) => {
            const on = o.value === lang;
            return (
              <li key={o.value} role="none">
                <button
                  type="button"
                  role="menuitemradio"
                  aria-checked={on}
                  lang={o.value}
                  onClick={() => {
                    setLang(o.value);
                    setOpen(false);
                  }}
                  className={`flex min-h-11 w-full items-center justify-between gap-3 px-4 text-left text-sm hover:bg-night-raised ${
                    on ? "font-semibold text-amber" : "text-ivory"
                  }`}
                >
                  {o.label}
                  {on && <span aria-hidden="true">✓</span>}
                </button>
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}

/** 지구본 그림(선만). 글자 색을 따라갑니다. */
function GlobeIcon() {
  return (
    <svg aria-hidden="true" viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.6">
      <circle cx="12" cy="12" r="9" />
      <path d="M3 12h18M12 3c2.5 2.7 3.8 5.7 3.8 9s-1.3 6.3-3.8 9c-2.5-2.7-3.8-5.7-3.8-9S9.5 5.7 12 3Z" />
    </svg>
  );
}
