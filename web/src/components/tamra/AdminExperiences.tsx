"use client";
// 관리자 모드 > 경험하기 체험: 체험하는 곳 찾기(이름 · 지역 · 체험 종류 · 프로그램, 숨김 여부) → 넣기 · 고치기 · 숨기기 · 되살리기.
// 술 관리(AdminSools 의 Manager)와 같은 차례입니다. 입력 검사는 lib/adminExperiences.ts 의 parseExperienceForm 이 먼저 합니다.
import { useState, type FormEvent } from "react";
import { useAdminExperiences } from "@/hooks/useAdminExperiences";
import type { AdminStatus } from "@/lib/admin";
import {
  EMPTY_EXPERIENCE_FORM,
  EMPTY_PROGRAM,
  formFromPlace,
  parseExperienceForm,
  type AdminExperience,
  type ExperienceErrors,
  type ExperienceForm,
  type ExperienceInput,
  type ProgramForm,
} from "@/lib/adminExperiences";
import { ADMIN, ADMIN_EXPERIENCE as T } from "@/lib/brand";
import { nightChip, notice } from "./ui";

const input =
  "min-h-11 w-full min-w-0 rounded-pill border border-night-line bg-night px-4 text-ivory placeholder:text-ash focus:border-amber focus:outline-none";
const area = "w-full rounded-soft border border-night-line bg-night p-4 text-sm text-ivory focus:border-amber focus:outline-none";
const STATUSES: { value: AdminStatus; label: string }[] = [
  { value: "all", label: ADMIN.statusAll },
  { value: "visible", label: T.statusVisible },
  { value: "hidden", label: T.statusHidden },
];

export function AdminExperiences({ password, handle }: { password: string | null; handle: (error: unknown) => string }) {
  const admin = useAdminExperiences(password, handle);
  const [q, setQ] = useState("");
  // 열려 있는 입력칸: null = 닫힘, { slug: null } = 새 곳, { slug } = 고치기
  const [editing, setEditing] = useState<{ slug: string | null; form: ExperienceForm; name: string } | null>(null);
  const [message, setMessage] = useState<{ text: string; error: boolean } | null>(null);

  function submit(event: FormEvent) {
    event.preventDefault();
    admin.search(q, admin.query.status);
  }

  async function toggleHidden(place: AdminExperience) {
    if (!place.hidden && !window.confirm(T.confirmHide(place.name))) return;
    const error = await admin.setHidden(place.slug, !place.hidden);
    setMessage(error ? { text: error, error: true } : null);
  }

  return (
    <div className="space-y-6">
      <form onSubmit={submit} role="search" className="space-y-3">
        <label htmlFor="admin-exp-q" className="block text-sm text-ivory-muted">
          {T.searchLabel}
        </label>
        <div className="flex gap-2">
          <input id="admin-exp-q" type="search" value={q} maxLength={60} onChange={(e) => setQ(e.target.value)} placeholder={T.searchPlaceholder} className={input} />
          <button type="submit" className="min-h-11 shrink-0 rounded-pill bg-amber px-5 font-semibold text-night">
            {ADMIN.search}
          </button>
        </div>
        <div className="flex flex-wrap gap-2">
          {STATUSES.map((s) => (
            <button key={s.value} type="button" aria-pressed={admin.query.status === s.value} className={nightChip(admin.query.status === s.value)} onClick={() => admin.search(q, s.value)}>
              {s.label}
            </button>
          ))}
          <button
            type="button"
            className={`${nightChip(false)} ml-auto !border-amber !text-amber`}
            onClick={() => {
              setEditing({ slug: null, form: EMPTY_EXPERIENCE_FORM, name: "" });
              setMessage(null);
            }}
          >
            + {T.add}
          </button>
        </div>
      </form>

      {message && (
        <p className={message.error ? "text-amber" : "text-ash"} role={message.error ? "alert" : "status"}>
          {message.text}
        </p>
      )}

      {editing && (
        <ExperienceEditor
          key={editing.slug ?? "new"}
          isNew={editing.slug === null}
          title={editing.slug ? T.formEdit(editing.name) : T.formNew}
          initial={editing.form}
          onCancel={() => setEditing(null)}
          onSave={async (value) => {
            const error = await admin.save(value, editing.slug);
            if (!error) {
              setEditing(null);
              setMessage({ text: ADMIN.saved, error: false });
            }
            return error;
          }}
        />
      )}

      <div aria-live="polite">
        {admin.listError && (
          <div className={`${notice} space-y-4`} role="alert">
            <p>{admin.listError}</p>
            <button type="button" className={nightChip(false)} onClick={admin.reload}>
              {ADMIN.retry}
            </button>
          </div>
        )}
        {!admin.listError && admin.items === null && (
          <p className={notice} role="status">
            {ADMIN.loading}
          </p>
        )}
        {!admin.listError && admin.items?.length === 0 && <p className={notice}>{T.empty}</p>}
        {!admin.listError && admin.items && admin.items.length > 0 && (
          <div className="space-y-3">
            <p className="text-sm text-ash">{T.count(admin.items.length, admin.total)}</p>
            <ul className="divide-y divide-night-line rounded-soft border border-night-line">
              {admin.items.map((place) => (
                <li key={place.slug} className={`flex flex-wrap items-center gap-3 px-5 py-4 ${place.hidden ? "opacity-60" : ""}`}>
                  <div className="min-w-0 flex-1">
                    <p className="font-semibold text-ivory">
                      {place.name}
                      {place.hidden && <span className="ml-2 rounded-pill border border-amber px-2 py-0.5 text-xs text-amber">{ADMIN.hiddenBadge}</span>}
                    </p>
                    <p className="text-sm text-ash">{[place.slug, place.area, T.programs(place.programs.length)].filter(Boolean).join(" · ")}</p>
                  </div>
                  <button
                    type="button"
                    className={`${nightChip(false)} !min-h-9 !text-xs`}
                    onClick={() => {
                      setEditing({ slug: place.slug, form: formFromPlace(place), name: place.name });
                      setMessage(null);
                      window.scrollTo({ top: 0, behavior: "smooth" });
                    }}
                  >
                    {ADMIN.edit}
                  </button>
                  <button type="button" className={`${nightChip(false)} !min-h-9 !text-xs`} onClick={() => toggleHidden(place)}>
                    {place.hidden ? ADMIN.restore : ADMIN.hide}
                  </button>
                </li>
              ))}
            </ul>
            {admin.moreError && (
              <p className="text-sm text-amber" role="alert">
                {admin.moreError}
              </p>
            )}
            {admin.hasMore && (
              <button type="button" className={nightChip(false)} onClick={admin.loadMore} disabled={admin.moreLoading}>
                {admin.moreLoading ? ADMIN.moreLoading : ADMIN.more}
              </button>
            )}
          </div>
        )}
      </div>
    </div>
  );
}

type FieldKey = keyof typeof T.fields;
const SHORT_FIELDS: FieldKey[] = ["name", "area", "contact", "booking", "address", "homepage", "instagram", "source", "checked"];
const PROGRAM_FIELDS = Object.keys(T.programFields) as (keyof ProgramForm)[];

function ExperienceEditor({
  isNew,
  title,
  initial,
  onSave,
  onCancel,
}: {
  isNew: boolean;
  title: string;
  initial: ExperienceForm;
  onSave: (input: ExperienceInput) => Promise<string | null>;
  onCancel: () => void;
}) {
  const [form, setForm] = useState(initial);
  const [errors, setErrors] = useState<ExperienceErrors>({});
  const [saving, setSaving] = useState(false);
  const [serverError, setServerError] = useState<string | null>(null);

  async function submit(event: FormEvent) {
    event.preventDefault();
    const result = parseExperienceForm(form, isNew);
    if ("errors" in result) {
      setErrors(result.errors);
      return;
    }
    setErrors({});
    setSaving(true);
    setServerError(await onSave(result.input));
    setSaving(false);
  }

  const setProgram = (i: number, key: keyof ProgramForm, value: string) =>
    setForm({ ...form, programs: form.programs.map((p, j) => (j === i ? { ...p, [key]: value } : p)) });

  const error = (key: string) => errors[key] && <p className="text-sm text-amber">{errors[key]}</p>;

  const field = (key: FieldKey, long = false) => (
    <div key={key} className={long ? "space-y-1 md:col-span-2" : "space-y-1"}>
      <label htmlFor={`exp-${key}`} className="block text-sm text-ivory-muted">
        {T.fields[key]}
      </label>
      {long ? (
        <textarea id={`exp-${key}`} rows={3} value={form[key]} onChange={(e) => setForm({ ...form, [key]: e.target.value })} aria-invalid={!!errors[key]} className={area} />
      ) : (
        <input
          id={`exp-${key}`}
          value={form[key]}
          disabled={key === "slug" && !isNew}
          onChange={(e) => setForm({ ...form, [key]: e.target.value })}
          aria-invalid={!!errors[key]}
          className={`${input} disabled:opacity-50`}
        />
      )}
      {error(key)}
    </div>
  );

  return (
    <form onSubmit={submit} className="space-y-5 rounded-soft border border-amber bg-night-card p-6" aria-label={title}>
      <h2 className="font-title text-xl font-bold">{title}</h2>
      <div className="grid gap-4 md:grid-cols-2">
        {field("slug")}
        {SHORT_FIELDS.map((key) => field(key))}
        {field("intro", true)}
        {field("kinds", true)}
      </div>

      <fieldset className="space-y-4">
        <legend className="font-semibold">{T.programsTitle}</legend>
        {error("programs")}
        {form.programs.map((program, i) => (
          <div key={i} className="space-y-3 rounded-soft border border-night-line p-4">
            <div className="flex items-center justify-between">
              <p className="text-sm font-semibold text-amber">{T.programLabel(i + 1)}</p>
              {form.programs.length > 1 && (
                <button
                  type="button"
                  className={`${nightChip(false)} !min-h-9 !text-xs`}
                  onClick={() => setForm({ ...form, programs: form.programs.filter((_, j) => j !== i) })}
                >
                  {T.removeProgram}
                </button>
              )}
            </div>
            <div className="grid gap-3 md:grid-cols-2">
              {PROGRAM_FIELDS.map((key) => (
                <div key={key} className={key === "what" ? "space-y-1 md:col-span-2" : "space-y-1"}>
                  <label htmlFor={`exp-p${i}-${key}`} className="block text-sm text-ivory-muted">
                    {T.programFields[key]}
                  </label>
                  <input id={`exp-p${i}-${key}`} value={program[key]} onChange={(e) => setProgram(i, key, e.target.value)} aria-invalid={!!errors[`programs.${i}.${key}`]} className={input} />
                  {error(`programs.${i}.${key}`)}
                </div>
              ))}
            </div>
          </div>
        ))}
        {form.programs.length < 20 && (
          <button type="button" className={nightChip(false)} onClick={() => setForm({ ...form, programs: [...form.programs, EMPTY_PROGRAM] })}>
            {T.addProgram}
          </button>
        )}
      </fieldset>

      <p className="text-xs text-ash">{T.englishNote}</p>
      {serverError && (
        <p className="text-amber" role="alert">
          {serverError}
        </p>
      )}
      <div className="flex gap-2">
        <button type="submit" disabled={saving} className="min-h-11 rounded-pill bg-amber px-6 font-semibold text-night disabled:opacity-40">
          {saving ? ADMIN.saving : ADMIN.save}
        </button>
        <button type="button" className={nightChip(false)} onClick={onCancel}>
          {ADMIN.cancel}
        </button>
      </div>
    </form>
  );
}
