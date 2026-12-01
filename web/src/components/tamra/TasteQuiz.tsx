"use client";
// 추천 화면(/pairing)의 아래쪽: 나에게 맞는 제주 술(취향 추천).
// 질문 세 개(도수 · 맛 · 재료)를 눌러 고르고 "추천 받기" → 서버가 고른 술을 이유와 함께 카드로 보여 줍니다.
// 고르는 중 · 찾는 중 · 결과 없음 · 오류(서버 꺼짐)를 모두 따로 보여 줍니다.
import { useTaste } from "@/hooks/useTaste";
import { TAMRA } from "@/lib/brand";
import type { TasteAnswers } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip, sectionHead } from "./ui";

const notice = "rounded-soft border border-night-line px-6 py-12 text-center text-ash";

export function TasteQuiz() {
  const { picked, ready, result, choose, submit, reset } = useTaste();

  return (
    <section aria-labelledby="taste-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h2 id="taste-title" className="font-serif text-3xl font-normal md:text-4xl">
            {TAMRA.tasteTitle}
          </h2>
          <p className="text-ash">{TAMRA.tasteLead}</p>
        </div>
      </div>

      <div className="space-y-8">
        {TAMRA.tasteQuestions.map((q, i) => (
          <fieldset key={q.key} className="space-y-3">
            <legend className="font-serif text-xl">
              <span className="mr-2 text-amber">{i + 1}</span>
              {q.question}
            </legend>
            <div className="flex flex-wrap gap-2">
              {q.options.map((o) => {
                const selected = picked[q.key] === o.value;
                return (
                  <button
                    key={o.value}
                    type="button"
                    aria-pressed={selected}
                    className={`${nightChip(selected)} gap-2`}
                    onClick={() => choose(q.key, o.value as TasteAnswers[typeof q.key])}
                  >
                    {o.label}
                    {o.hint && <span className={selected ? "text-night/70" : "text-ash"}>{o.hint}</span>}
                  </button>
                );
              })}
            </div>
          </fieldset>
        ))}

        <div className="flex flex-wrap items-center gap-3">
          <button
            type="button"
            onClick={submit}
            disabled={!ready || result.status === "loading"}
            className="min-h-12 rounded-pill bg-amber px-7 font-semibold text-night disabled:opacity-40"
          >
            {TAMRA.tasteButton}
          </button>
          {(Object.keys(picked).length > 0 || result.status !== "idle") && (
            <button type="button" onClick={reset} className={nightChip(false)}>
              {TAMRA.tasteReset}
            </button>
          )}
          {!ready && <p className="text-sm text-ash">{TAMRA.tasteNeedAll}</p>}
        </div>
      </div>

      <div aria-live="polite">
        {result.status === "loading" && (
          <p className={notice} role="status">
            {TAMRA.tasteLoading}
          </p>
        )}

        {result.status === "error" && (
          <div className={`${notice} space-y-4`} role="alert">
            <p>{result.message}</p>
            <button type="button" className={nightChip(false)} onClick={submit}>
              {TAMRA.soolRetry}
            </button>
          </div>
        )}

        {result.status === "ready" && result.data.total === 0 && <p className={notice}>{TAMRA.tasteEmpty}</p>}

        {result.status === "ready" && result.data.total > 0 && (
          <div className="space-y-6">
            <div className="space-y-1">
              <p className="font-serif text-xl text-amber">{TAMRA.tasteResult(result.data.total)}</p>
              <p className="text-sm text-ash">{TAMRA.tasteNote}</p>
            </div>
            <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3">
              {result.data.items.map((pick) => (
                <SoolCard key={pick.sool.id} sool={pick.sool} note={pick.reasons.join(" · ")} />
              ))}
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
