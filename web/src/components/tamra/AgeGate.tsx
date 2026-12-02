"use client";
// 사이트 입구의 나이 확인 창. 들어올 때마다 묻습니다(답을 저장하지 않음).
// 확인 전에는 본문 위를 어두운 덮개로 가리고, 본문은 inert 로 막아 키보드로도 들어가지 못하게 합니다.
// 맨 아래에 언어 고르기를 두어, 한국어를 못 읽는 방문객도 답하기 전에 영어로 바꿀 수 있게 합니다.
// "예" → 본문을 보여 줌 / "아니요" → 볼 수 없다는 안내 + 잘못 눌렀을 때 다시 답하기.
import { useEffect, useRef } from "react";
import { useAgeGate } from "@/hooks/useAgeGate";
import { useText } from "@/hooks/useLang";
import { BrandLogo } from "./BrandLogo";
import { LanguageSwitch } from "./LanguageSwitch";

export function AgeGate({ children }: { children: React.ReactNode }) {
  const { status, confirm, decline, retry } = useAgeGate();
  const open = status !== "ok";
  const firstButton = useRef<HTMLButtonElement>(null);
  const t = useText();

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
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-night px-4 text-ivory">
          <div
            role="dialog"
            aria-modal="true"
            aria-labelledby="age-gate-title"
            aria-describedby="age-gate-body"
            className="w-full max-w-md space-y-8 text-center"
          >
            <BrandLogo name={t.name} className="mx-auto h-20 w-auto" />

            {status === "ask" ? (
              <>
                <div className="space-y-3">
                  <h2 id="age-gate-title" className="font-title text-3xl font-bold leading-snug">
                    {t.ageQuestion}
                  </h2>
                  <p id="age-gate-body" className="text-sm leading-relaxed text-ash">
                    {t.ageBody}
                  </p>
                </div>
                <div className="flex flex-col gap-3 sm:flex-row">
                  <button
                    ref={firstButton}
                    type="button"
                    onClick={confirm}
                    className="min-h-13 flex-1 rounded-full bg-amber font-medium text-night hover:opacity-90"
                  >
                    {t.ageYes}
                  </button>
                  <button
                    type="button"
                    onClick={decline}
                    className="min-h-13 flex-1 rounded-full border border-night-line hover:border-amber"
                  >
                    {t.ageNo}
                  </button>
                </div>
              </>
            ) : (
              <>
                <div className="space-y-3">
                  <h2 id="age-gate-title" className="font-title text-3xl font-bold leading-snug">
                    {t.ageDeclinedTitle}
                  </h2>
                  <p id="age-gate-body" className="text-sm leading-relaxed text-ash">
                    {t.ageDeclinedBody}
                  </p>
                </div>
                <button
                  ref={firstButton}
                  type="button"
                  onClick={retry}
                  className="min-h-11 text-sm text-ash underline-offset-4 hover:text-ivory hover:underline"
                >
                  {t.ageRetry}
                </button>
              </>
            )}

            <p className="text-xs text-ash">{t.learningNotice}</p>

            {/* 언어 고르기는 맨 아래에(사용자 요청: 맨 위에 있으면 질문보다 먼저 눈에 걸림).
                창 아래쪽이라 목록은 위로 열고, 좁은 화면에서도 "한국어"처럼 지금 언어 이름을 보여 줍니다. */}
            <div className="flex justify-center">
              <LanguageSwitch openUp showLabel />
            </div>
          </div>
        </div>
      )}
    </>
  );
}
