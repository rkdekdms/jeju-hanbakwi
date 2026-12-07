"use client";
// 홈 칵테일 아래: 내가 만들어 본 배합을 적어 두는 노트. 이 브라우저에만 저장하고 남에게 보여 주지 않습니다
// (확인되지 않은 비율을 추천처럼 퍼뜨리지 않으려고). 바탕 술은 우리 목록에서만 고릅니다.
// 서버가 꺼져 있으면 술 목록 대신 홈 칵테일의 바탕 술만 고를 수 있게 물러납니다.
import { useState } from "react";
import { useCocktailNotes } from "@/hooks/useCocktailNotes";
import { useLang } from "@/hooks/useLang";
import { useSools } from "@/hooks/useSools";
import { cocktailsFor } from "@/lib/cocktails";
import {
  EMPTY_DRAFT,
  NOTE_LIMITS,
  draftFromRecipe,
  draftOf,
  noteSoolOptions,
  recipeFor,
  type CocktailNote,
  type NoteDraft,
  type NoteError,
} from "@/lib/cocktailNotes";
import { textFor } from "@/lib/lang";
import { nightChip } from "./ui";

const field =
  "w-full min-w-0 rounded-soft border border-night-line bg-night-card px-4 py-3 text-ivory placeholder:text-ash focus:border-amber focus:outline-none";

export function CocktailNotes() {
  const lang = useLang();
  const t = textFor(lang);
  const { notes, save, remove } = useCocktailNotes();
  // 폼: null = 닫힘, { id 없음 } = 새로 적기, { id } = 고치기
  const [form, setForm] = useState<{ id?: string; draft: NoteDraft } | null>(null);
  const [error, setError] = useState<NoteError | "storage" | null>(null);

  const open = (id?: string, draft: NoteDraft = EMPTY_DRAFT) => {
    setForm({ id, draft });
    setError(null);
  };
  const submit = () => {
    if (!form) return;
    const e = save(form.draft, form.id);
    setError(e);
    if (!e) setForm(null);
  };
  const del = (n: CocktailNote) => {
    if (window.confirm(t.notesDeleteConfirm)) remove(n.id);
  };

  return (
    <section aria-labelledby="notes-title" className="space-y-5 border-t border-night-line pt-8">
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div className="space-y-1">
          <h3 id="notes-title" className="font-title text-3xl font-bold">
            {t.notesTitle}
          </h3>
          <p className="text-base text-ivory-muted">{t.notesLead}</p>
        </div>
        {!form && (
          <button type="button" onClick={() => open()} className="min-h-12 shrink-0 rounded-pill bg-amber px-6 font-semibold text-night">
            {t.notesAdd}
          </button>
        )}
      </div>

      {form && (
        <NoteForm
          draft={form.draft}
          error={error}
          onChange={(draft) => setForm({ ...form, draft })}
          onSubmit={submit}
          onCancel={() => setForm(null)}
        />
      )}

      {notes.length === 0 ? (
        !form && <p className="rounded-soft border border-dashed border-night-line p-5 text-base text-ivory-muted">{t.notesEmpty}</p>
      ) : (
        <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {notes.map((n) => (
            <li key={n.id}>
              <article className="flex h-full flex-col gap-2 rounded-soft border border-night-line bg-night-card p-5">
                <p className="text-xs text-ash">{t.notesBadge}</p>
                <h4 className="font-title text-xl font-bold break-words">{n.name}</h4>
                <p className="text-sm text-ash">
                  {t.cocktailBase} · {n.soolName}
                </p>
                {n.rating > 0 && (
                  <p className="text-amber" aria-label={`${t.notesRating} ${n.rating}/5`}>
                    {"★".repeat(n.rating)}
                    <span className="text-night-line">{"★".repeat(5 - n.rating)}</span>
                  </p>
                )}
                <p className="text-sm font-semibold whitespace-pre-line break-words text-amber">{n.ingredients}</p>
                {n.memo && <p className="text-sm leading-relaxed whitespace-pre-line break-words text-ivory-muted">{n.memo}</p>}
                <div className="mt-auto flex gap-2 pt-2">
                  <button type="button" className={nightChip(false)} onClick={() => open(n.id, draftOf(n))}>
                    {t.notesEdit}
                  </button>
                  <button type="button" className={nightChip(false)} onClick={() => del(n)}>
                    {t.notesDelete}
                  </button>
                </div>
              </article>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

function NoteForm({
  draft,
  error,
  onChange,
  onSubmit,
  onCancel,
}: {
  draft: NoteDraft;
  error: NoteError | "storage" | null;
  onChange: (d: NoteDraft) => void;
  onSubmit: () => void;
  onCancel: () => void;
}) {
  const lang = useLang();
  const t = textFor(lang);
  const { state } = useSools();
  const cocktails = cocktailsFor(lang);
  const options = noteSoolOptions(state.status === "ready" ? state.data.items : null, cocktails);
  // 고치는 노트의 술이 지금 목록에 없어도(서버가 꺼짐 등) 선택이 빈칸이 되지 않게 그대로 남깁니다.
  if (draft.soolId && !options.some((o) => o.id === draft.soolId)) options.unshift({ id: draft.soolId, name: draft.soolName });
  const recipe = draft.soolId ? recipeFor(draft.soolId, cocktails) : undefined;

  return (
    <form
      className="space-y-4 rounded-soft border border-night-line p-5"
      onSubmit={(e) => {
        e.preventDefault();
        onSubmit();
      }}
    >
      <label className="block space-y-2">
        <span className="text-sm text-ash">{t.notesSool}</span>
        <select
          className={field}
          value={draft.soolId}
          onChange={(e) => {
            const o = options.find((x) => x.id === e.target.value);
            onChange({ ...draft, soolId: o?.id ?? "", soolName: o?.name ?? "" });
          }}
        >
          <option value="">{t.notesSoolPick}</option>
          {options.map((o) => (
            <option key={o.id} value={o.id}>
              {o.name}
            </option>
          ))}
        </select>
      </label>
      {recipe && (
        <button type="button" className={nightChip(false)} onClick={() => onChange(draftFromRecipe(draft, recipe))}>
          {t.notesFromRecipe} · {recipe.name}
        </button>
      )}
      <label className="block space-y-2">
        <span className="text-sm text-ash">{t.notesName}</span>
        <input
          className={field}
          value={draft.name}
          maxLength={NOTE_LIMITS.name}
          onChange={(e) => onChange({ ...draft, name: e.target.value })}
        />
      </label>
      <label className="block space-y-2">
        <span className="text-sm text-ash">{t.notesIngredients}</span>
        <textarea
          className={field}
          rows={4}
          value={draft.ingredients}
          maxLength={NOTE_LIMITS.ingredients}
          placeholder={t.notesIngredientsHint}
          onChange={(e) => onChange({ ...draft, ingredients: e.target.value })}
        />
      </label>
      <label className="block space-y-2">
        <span className="text-sm text-ash">{t.notesMemo}</span>
        <textarea
          className={field}
          rows={2}
          value={draft.memo}
          maxLength={NOTE_LIMITS.memo}
          onChange={(e) => onChange({ ...draft, memo: e.target.value })}
        />
      </label>
      <fieldset className="space-y-2">
        <legend className="text-sm text-ash">{t.notesRating}</legend>
        <div className="flex gap-1">
          {[1, 2, 3, 4, 5].map((n) => (
            <button
              key={n}
              type="button"
              aria-label={`${n}/5`}
              aria-pressed={draft.rating >= n}
              // 같은 별을 다시 누르면 별점을 지웁니다.
              onClick={() => onChange({ ...draft, rating: draft.rating === n ? 0 : n })}
              className={`min-h-11 min-w-11 text-2xl ${draft.rating >= n ? "text-amber" : "text-night-line"}`}
            >
              ★
            </button>
          ))}
        </div>
      </fieldset>
      {error && (
        <p role="alert" className="text-sm text-amber">
          {t.notesErrors[error]}
        </p>
      )}
      <div className="flex gap-2">
        <button type="submit" className="min-h-12 shrink-0 rounded-pill bg-amber px-6 font-semibold text-night">
          {t.notesSave}
        </button>
        <button type="button" className={nightChip(false)} onClick={onCancel}>
          {t.notesCancel}
        </button>
      </div>
    </form>
  );
}
