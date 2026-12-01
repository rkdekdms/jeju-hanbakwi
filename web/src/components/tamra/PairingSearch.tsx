"use client";
// 음식으로 찾기 화면(/pairing)의 본문: 음식 이름 입력(또는 예시 칩) → 서버 추천 → 이유와 함께 술 카드.
// 고르는 일은 서버(AI 추천 + services/sool_pairing.py 규칙)가 하고, 화면은 받은 순서 그대로 보여 줍니다.
// 아직 안 찾음 · 찾는 중 · 결과 없음 · 오류(서버 꺼짐)를 모두 따로 보여 줍니다.
import { useState, type FormEvent } from "react";
import { usePairing } from "@/hooks/usePairing";
import { TAMRA } from "@/lib/brand";
import { MAX_FOOD_LENGTH, normalizeFood, pickNote } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip, sectionHead, sectionTitle } from "./ui";

const notice = "rounded-soft border border-night-line px-6 py-12 text-center text-ash";

export function PairingSearch() {
  const [input, setInput] = useState("");
  const { state, search } = usePairing();

  function submit(event: FormEvent) {
    event.preventDefault();
    search(input);
  }

  function pick(food: string) {
    setInput(food);
    search(food);
  }

  return (
    <section aria-labelledby="pairing-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          {/* 따로 있는 화면(/pairing)의 제목이라 h1 입니다. */}
          <h1 id="pairing-title" className={sectionTitle}>
            {TAMRA.pairingTitle}
          </h1>
          <p className="text-ash">{TAMRA.pairingLead}</p>
        </div>
      </div>

      <form onSubmit={submit} role="search" className="space-y-4">
        <label htmlFor="food" className="block text-sm text-ivory-muted">
          {TAMRA.pairingLabel}
        </label>
        <div className="flex gap-2">
          <input
            id="food"
            type="search"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            maxLength={MAX_FOOD_LENGTH}
            placeholder={TAMRA.pairingPlaceholder}
            autoComplete="off"
            className="min-h-12 w-full min-w-0 rounded-pill border border-night-line bg-night-card px-5 text-ivory placeholder:text-ash focus:border-amber focus:outline-none"
          />
          <button
            type="submit"
            disabled={!normalizeFood(input) || state.status === "loading"}
            className="min-h-12 shrink-0 rounded-pill bg-amber px-6 font-semibold text-night disabled:opacity-40"
          >
            {TAMRA.pairingButton}
          </button>
        </div>
        <div className="flex flex-wrap gap-2" aria-label="예시 음식">
          {TAMRA.pairingExamples.map((food) => (
            <button key={food} type="button" className={nightChip(false)} onClick={() => pick(food)}>
              {food}
            </button>
          ))}
        </div>
      </form>

      <div aria-live="polite">
        {state.status === "idle" && <p className={notice}>{TAMRA.pairingIdle}</p>}

        {state.status === "loading" && (
          <p className={notice} role="status">
            {TAMRA.pairingLoading}
          </p>
        )}

        {state.status === "error" && (
          <div className={`${notice} space-y-4`} role="alert">
            <p>{state.message}</p>
            <button type="button" className={nightChip(false)} onClick={() => search(state.food)}>
              {TAMRA.soolRetry}
            </button>
          </div>
        )}

        {state.status === "ready" && state.data.total === 0 && <p className={notice}>{TAMRA.pairingEmpty(state.data.food)}</p>}

        {state.status === "ready" && state.data.total > 0 && (
          <div className="space-y-6">
            <div className="space-y-1">
              <p className="font-serif text-xl text-amber">{TAMRA.pairingResult(state.data.food, state.data.total)}</p>
              <p className="text-sm text-ash">{state.data.mode === "ai" ? TAMRA.pairingNoteAi : TAMRA.pairingNote}</p>
            </div>
            <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3">
              {state.data.items.map((pickItem) => (
                <SoolCard key={pickItem.sool.id} sool={pickItem.sool} note={pickNote(pickItem)} />
              ))}
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
