"use client";
// 추천 화면의 "선물 고르기": 누구에게 · 예산 · 취향 → 서버(GET /sools/gift) 추천 → 이유와 함께 술 카드.
// 상태 흐름(찾는 중 · 오류 · 결과)은 음식 찾기와 같은 usePairing 을 쓰고, 세 칸을 한 줄로 합치는 일은 lib/gift.ts 가 합니다.
// 아직 안 찾음 · 찾는 중 · 결과 없음 · 오류(서버 꺼짐)를 모두 따로 보여 줍니다.
import { useState, type FormEvent } from "react";
import { usePairing } from "@/hooks/usePairing";
import { useLang } from "@/hooks/useLang";
import { getGift } from "@/lib/api";
import { composeWish, normalizeWish, type GiftForm } from "@/lib/gift";
import { textFor } from "@/lib/lang";
import { AiQuotaNote } from "./AiQuotaNote";
import { SoolCard } from "./SoolCard";
import { nightChip, sectionHead } from "./ui";

const notice = "rounded-soft border border-night-line px-6 py-12 text-center text-ash";
const field =
  "min-h-12 w-full min-w-0 rounded-pill border border-night-line bg-night-card px-5 text-ivory placeholder:text-ash focus:border-amber focus:outline-none";

export function GiftPicker() {
  const [form, setForm] = useState<GiftForm>({ who: "", budget: "", taste: "" });
  const { state, search } = usePairing(getGift, normalizeWish);
  const lang = useLang();
  const t = textFor(lang);

  function submit(event: FormEvent) {
    event.preventDefault();
    search(composeWish(form));
  }

  function pick(example: GiftForm) {
    setForm(example);
    search(composeWish(example));
  }

  const set = (key: keyof GiftForm) => (e: { target: { value: string } }) => setForm({ ...form, [key]: e.target.value });

  return (
    <section aria-labelledby="gift-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h2 id="gift-title" className="font-title text-3xl font-bold md:text-4xl">
            {t.giftTitle}
          </h2>
          <p className="text-ash">{t.giftLead}</p>
        </div>
      </div>

      <form onSubmit={submit} className="space-y-4">
        {/* 버튼은 입력칸 바로 옆(넓은 화면)·아래 꽉 찬 줄(휴대폰)에 둡니다. 음식 찾기의 찾기 버튼과 같은 자리 */}
        <div className="grid gap-3 md:grid-cols-[1fr_1fr_1fr_auto]">
          <input aria-label={t.giftWho} placeholder={t.giftWho} value={form.who} onChange={set("who")} maxLength={30} autoComplete="off" className={field} />
          <input aria-label={t.giftBudget} placeholder={t.giftBudget} value={form.budget} onChange={set("budget")} maxLength={20} autoComplete="off" className={field} />
          <input aria-label={t.giftTaste} placeholder={t.giftTaste} value={form.taste} onChange={set("taste")} maxLength={30} autoComplete="off" className={field} />
          <button
            type="submit"
            disabled={!composeWish(form) || state.status === "loading"}
            className="min-h-12 rounded-pill bg-amber px-6 font-semibold text-night disabled:opacity-40"
          >
            {t.giftButton}
          </button>
        </div>
        <div className="flex flex-wrap gap-2" aria-label={t.giftExamplesLabel}>
          {t.giftExamples.map((example) => (
            <button key={example.who} type="button" className={nightChip(false)} onClick={() => pick(example)}>
              {example.label}
            </button>
          ))}
        </div>
      </form>

      <div aria-live="polite">
        {state.status === "idle" && <p className={notice}>{t.giftIdle}</p>}

        {state.status === "loading" && (
          <p className={notice} role="status">
            {t.giftLoading}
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

        {state.status === "ready" && state.data.total === 0 && <p className={notice}>{t.giftEmpty}</p>}

        {state.status === "ready" && state.data.total > 0 && (
          <div className="space-y-6">
            <div className="space-y-1">
              <p className="font-title text-xl text-amber">{t.giftResult(state.data.total)}</p>
              <p className="text-sm text-ash">{state.data.mode === "ai" ? t.giftNoteAi : t.giftNote}</p>
            </div>
            <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3">
              {state.data.items.map((item) => (
                // 서버가 준 이유 글은 한국어뿐이라, 영어 화면에서는 누가 골랐는지만 보여 줍니다.
                <SoolCard key={item.sool.id} sool={item.sool} note={lang === "ko" ? item.reason : t.pickBy(item.by, item.score)} />
              ))}
            </div>
          </div>
        )}

        {state.status === "ready" && state.data.quota && (
          <div className="mt-6">
            <AiQuotaNote quota={state.data.quota} onRetry={() => search(state.data.food)} />
          </div>
        )}
      </div>
    </section>
  );
}
