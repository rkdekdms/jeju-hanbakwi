"use client";
// 탐라아라길 화면 입구의 나이 확인 창.
// 확인 전에는 본문 위를 어두운 덮개로 가리고, 본문은 inert 로 막아 키보드로도 들어가지 못하게 합니다.
// "예" → 하루 동안 다시 묻지 않음 / "아니요" → 안내와 함께 제주 한 바퀴로 돌아가는 링크.
import Link from "next/link";
import { useEffect, useRef } from "react";
import { TAMRA } from "@/lib/brand";
import { useAgeGate } from "@/hooks/useAgeGate";

export function AgeGate({ children }: { children: React.ReactNode }) {
  const { status, confirm, decline, retry } = useAgeGate();
  const open = status !== "ok";
  const firstButton = useRef<HTMLButtonElement>(null);

  // 창이 떠 있는 동안 뒤 화면이 스크롤되지 않게 하고, 첫 버튼에 포커스를 둡니다.
  useEffect(() => {
    if (!open) return;
    const before = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    firstButton.current?.focus();
    return () => {
      document.body.style.overflow = before;
    };
  }, [open, status]);

  return (
    <>
      <div inert={open}>{children}</div>

      {open && (
        // 덮개는 탐라아라길 틀(text-ivory) 밖에 있으므로 글자색을 여기서 다시 정합니다.
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-night px-4 text-ivory">
          {status !== "checking" && (
            <div
              role="dialog"
              aria-modal="true"
              aria-labelledby="age-gate-title"
              aria-describedby="age-gate-body"
              className="w-full max-w-md space-y-8 text-center"
            >
              <p className="font-serif text-2xl tracking-wider">{TAMRA.name}</p>

              {status === "ask" && (
                <>
                  <div className="space-y-3">
                    <h2 id="age-gate-title" className="font-serif text-3xl font-normal leading-snug">
                      {TAMRA.ageQuestion}
                    </h2>
                    <p id="age-gate-body" className="text-sm leading-relaxed text-ash">
                      {TAMRA.ageBody}
                    </p>
                  </div>
                  <div className="flex flex-col gap-3 sm:flex-row">
                    <button
                      ref={firstButton}
                      type="button"
                      onClick={confirm}
                      className="min-h-13 flex-1 rounded-soft bg-amber font-medium text-night hover:opacity-90"
                    >
                      {TAMRA.ageYes}
                    </button>
                    <button
                      type="button"
                      onClick={decline}
                      className="min-h-13 flex-1 rounded-soft border border-night-line hover:border-amber"
                    >
                      {TAMRA.ageNo}
                    </button>
                  </div>
                </>
              )}

              {status === "declined" && (
                <>
                  <div className="space-y-3">
                    <h2 id="age-gate-title" className="font-serif text-3xl font-normal leading-snug">
                      {TAMRA.ageDeclinedTitle}
                    </h2>
                    <p id="age-gate-body" className="text-sm leading-relaxed text-ash">
                      {TAMRA.ageDeclinedBody}
                    </p>
                  </div>
                  <div className="flex flex-col gap-3">
                    <Link
                      href="/"
                      className="flex min-h-13 items-center justify-center rounded-soft bg-amber font-medium text-night hover:opacity-90"
                    >
                      {TAMRA.ageGoHome}
                    </Link>
                    <button ref={firstButton} type="button" onClick={retry} className="min-h-11 text-sm text-ash hover:text-ivory">
                      {TAMRA.ageRetry}
                    </button>
                  </div>
                </>
              )}

              <p className="text-xs text-ash">{TAMRA.learningNotice}</p>
            </div>
          )}
        </div>
      )}
    </>
  );
}
