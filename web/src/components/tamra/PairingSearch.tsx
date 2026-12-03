"use client";
// 추천 화면(/pairing)의 위쪽, 음식으로 찾기: 음식 이름 입력(또는 예시 칩) → 서버 추천 → 이유와 함께 술 카드.
// 고르는 일은 서버(AI 추천 + services/sool_pairing.py 규칙)가 하고, 화면은 받은 순서 그대로 보여 줍니다.
// 아직 안 찾음 · 찾는 중 · 결과 없음 · 오류(서버 꺼짐)를 모두 따로 보여 줍니다.
import { useState, type FormEvent } from "react";
import { usePairing } from "@/hooks/usePairing";
import { useLang } from "@/hooks/useLang";
import { pairingNoteFor, textFor } from "@/lib/lang";
import { MAX_FOOD_LENGTH, normalizeFood } from "@/lib/sool";
import { AiQuotaNote } from "./AiQuotaNote";
import { SoolCard } from "./SoolCard";
import { nightChip, sectionHead } from "./ui";

const notice = "rounded-soft border border-night-line px-6 py-12 text-center text-ash";

export function PairingSearch() {
  const [input, setInput] = useState("");
  const { state, search } = usePairing();
  const lang = useLang();
  const t = textFor(lang);

  function submit(event: FormEvent) {
    event.preventDefault();
    search(input);
  }

  // 예시 칩은 영어 화면에서도 한국어 음식 이름을 보냅니다(서버 규칙이 한국어 낱말을 봐서). 입력칸에도 그 이름을 넣어 보여 줍니다.
  function pick(food: string) {
    setInput(food);
    search(food);
  }

  return (
    <section aria-labelledby="pairing-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h2 id="pairing-title" className="font-title text-3xl font-bold md:text-4xl">
            {t.pairingTitle}
          </h2>
          <p className="text-ash">{t.pairingLead}</p>
        </div>
      </div>

      <form onSubmit={submit} role="search" className="space-y-4">
        <label htmlFor="food" className="block text-sm text-ivory-muted">
          {t.pairingLabel}
        </label>
        <div className="flex gap-2">
          <input
            id="food"
            type="search"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            maxLength={MAX_FOOD_LENGTH}
            placeholder={t.pairingPlaceholder}
            autoComplete="off"
            className="min-h-12 w-full min-w-0 rounded-pill border border-night-line bg-night-card px-5 text-ivory placeholder:text-ash focus:border-amber focus:outline-none"
          />
          <button
            type="submit"
            disabled={!normalizeFood(input) || state.status === "loading"}
            className="min-h-12 shrink-0 rounded-pill bg-amber px-6 font-semibold text-night disabled:opacity-40"
          >
            {t.pairingButton}
          </button>
        </div>
        <div className="flex flex-wrap gap-2" aria-label={t.pairingExamplesLabel}>
          {t.pairingExamples.map((food) => (
            <button key={food.value} type="button" className={nightChip(false)} onClick={() => pick(food.value)}>
              {food.label}
            </button>
          ))}
        </div>
      </form>

      <div aria-live="polite">
        {state.status === "idle" && <p className={notice}>{t.pairingIdle}</p>}

        {state.status === "loading" && (
          <p className={notice} role="status">
            {t.pairingLoading}
          </p>
        )}

        {state.status === "error" && (
          <div className={`${notice} space-y-4`} role="alert">
            <p>{state.message}</p>
            <button type="button" className={nightChip(false)} onClick={() => search(state.food)}>
              {t.soolRetry}
            </button>
          </div>
        )}

        {state.status === "ready" && state.data.total === 0 && <p className={notice}>{t.pairingEmpty(state.data.food)}</p>}

        {state.status === "ready" && state.data.total > 0 && (
          <div className="space-y-6">
            <div className="space-y-1">
              <p className="font-title text-xl text-amber">{t.pairingResult(state.data.food, state.data.total)}</p>
              <p className="text-sm text-ash">{state.data.mode === "ai" ? t.pairingNoteAi : t.pairingNote}</p>
            </div>
            <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3">
              {state.data.items.map((pickItem) => (
                <SoolCard key={pickItem.sool.id} sool={pickItem.sool} note={pairingNoteFor(pickItem, lang)} />
              ))}
            </div>
          </div>
        )}

        {/* AI 를 몇 번 더 쓸 수 있는지 · 내 키 칸. 결과가 없어도 보여 줍니다(키가 틀렸다는 안내 등). */}
        {state.status === "ready" && state.data.quota && (
          <div className="mt-6">
            <AiQuotaNote quota={state.data.quota} onRetry={() => search(state.data.food)} />
          </div>
        )}
      </div>
    </section>
  );
}
