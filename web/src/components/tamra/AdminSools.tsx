"use client";
// 관리자 모드(/admin): 비밀번호 → [술 | 경험하기 체험] 탭 → 찾기(숨김 여부) → 넣기 · 고치기 · 숨기기 · 되살리기.
// 체험 쪽 화면은 AdminExperiences.tsx 에 있고, 비밀번호는 여기(useAdmin)서 함께 씁니다.
// 고르고 저장하는 일은 서버(/admin/…)가 하고, 입력 검사는 lib/admin.ts 의 parseForm 이 먼저 합니다.
// 불러오는 중 · 결과 없음 · 오류(서버 꺼짐 · 비밀번호 틀림 · DB 준비 안 됨)를 모두 따로 보여 줍니다.
import { useState, type FormEvent } from "react";
import { useAdmin } from "@/hooks/useAdmin";
import { EMPTY_FORM, formFromSool, parseForm, type AdminSool, type AdminStatus, type SoolForm, type SoolInput } from "@/lib/admin";
import { ADMIN, ADMIN_AI } from "@/lib/brand";
import { formatSpec } from "@/lib/sool";
import { AdminAi } from "./AdminAi";
import { AdminExperiences } from "./AdminExperiences";
import { nightChip, sectionHead } from "./ui";

const input =
  "min-h-11 w-full min-w-0 rounded-pill border border-night-line bg-night px-4 text-ivory placeholder:text-ash focus:border-amber focus:outline-none";
const notice = "rounded-soft border border-night-line px-6 py-10 text-center text-ash";
const STATUSES: { value: AdminStatus; label: string }[] = [
  { value: "all", label: ADMIN.statusAll },
  { value: "visible", label: ADMIN.statusVisible },
  { value: "hidden", label: ADMIN.statusHidden },
];

export function AdminSools() {
  const admin = useAdmin();
  const [tab, setTab] = useState<"ai" | "sools" | "experiences">("ai");
  return (
    <section aria-labelledby="admin-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h1 id="admin-title" className="font-title text-3xl font-bold md:text-4xl">
            {ADMIN.title}
          </h1>
          <p className="text-ash">{ADMIN.lead}</p>
        </div>
        {admin.loggedIn && (
          <button type="button" className={nightChip(false)} onClick={admin.logout}>
            {ADMIN.logout}
          </button>
        )}
      </div>
      {admin.loggedIn ? (
        <div className="space-y-6">
          <div role="tablist" className="flex gap-2">
            {(["ai", "sools", "experiences"] as const).map((key) => (
              <button key={key} type="button" role="tab" aria-selected={tab === key} className={nightChip(tab === key)} onClick={() => setTab(key)}>
                {key === "ai" ? ADMIN_AI.tab : key === "sools" ? ADMIN.tabSools : ADMIN.tabExperiences}
              </button>
            ))}
          </div>
          {tab === "ai" ? (
            <AdminAi password={admin.password} handle={admin.handle} />
          ) : tab === "sools" ? (
            <Manager admin={admin} />
          ) : (
            <AdminExperiences password={admin.password} handle={admin.handle} />
          )}
        </div>
      ) : (
        <Login admin={admin} />
      )}
    </section>
  );
}

type Admin = ReturnType<typeof useAdmin>;

function Login({ admin }: { admin: Admin }) {
  const [password, setPassword] = useState("");
  function submit(event: FormEvent) {
    event.preventDefault();
    admin.login(password);
  }
  return (
    <form onSubmit={submit} className="max-w-md space-y-3">
      <label htmlFor="admin-password" className="block text-sm text-ivory-muted">
        {ADMIN.passwordLabel}
      </label>
      <div className="flex gap-2">
        <input
          id="admin-password"
          type="password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          autoComplete="current-password"
          className={input}
        />
        <button
          type="submit"
          disabled={!password.trim() || admin.checking}
          className="min-h-11 shrink-0 rounded-pill bg-amber px-5 font-semibold text-night disabled:opacity-40"
        >
          {admin.checking ? ADMIN.checking : ADMIN.enter}
        </button>
      </div>
      {admin.loginError && (
        <p className="text-amber" role="alert">
          {admin.loginError}
        </p>
      )}
    </form>
  );
}

function Manager({ admin }: { admin: Admin }) {
  const [q, setQ] = useState(admin.query.q);
  // 열려 있는 입력칸: null = 닫힘, { id: null } = 새 술, { id } = 고치기
  const [editing, setEditing] = useState<{ id: string | null; form: SoolForm; name: string } | null>(null);
  const [message, setMessage] = useState<{ text: string; error: boolean } | null>(null);

  function submit(event: FormEvent) {
    event.preventDefault();
    admin.search(q, admin.query.status);
  }

  async function toggleHidden(sool: AdminSool) {
    if (!sool.hidden && !window.confirm(ADMIN.confirmHide(sool.name))) return;
    const error = await admin.setHidden(sool.id, !sool.hidden);
    setMessage(error ? { text: error, error: true } : null);
  }

  return (
    <div className="space-y-6">
      <form onSubmit={submit} role="search" className="space-y-3">
        <label htmlFor="admin-q" className="block text-sm text-ivory-muted">
          {ADMIN.searchLabel}
        </label>
        <div className="flex gap-2">
          <input id="admin-q" type="search" value={q} maxLength={60} onChange={(e) => setQ(e.target.value)} placeholder={ADMIN.searchPlaceholder} className={input} />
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
              setEditing({ id: null, form: EMPTY_FORM, name: "" });
              setMessage(null);
            }}
          >
            + {ADMIN.add}
          </button>
        </div>
      </form>

      {message && (
        <p className={message.error ? "text-amber" : "text-ash"} role={message.error ? "alert" : "status"}>
          {message.text}
        </p>
      )}

      {editing && (
        <SoolEditor
          key={editing.id ?? "new"}
          title={editing.id ? ADMIN.formEdit(editing.name) : ADMIN.formNew}
          initial={editing.form}
          onCancel={() => setEditing(null)}
          onSave={async (inputValue) => {
            const error = await admin.save(inputValue, editing.id);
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
        {!admin.listError && admin.items?.length === 0 && <p className={notice}>{ADMIN.empty}</p>}
        {!admin.listError && admin.items && admin.items.length > 0 && (
          <div className="space-y-3">
            <p className="text-sm text-ash">{ADMIN.count(admin.items.length, admin.total)}</p>
            <ul className="divide-y divide-night-line rounded-soft border border-night-line">
              {admin.items.map((sool) => (
                <li key={sool.id} className={`flex flex-wrap items-center gap-3 px-5 py-4 ${sool.hidden ? "opacity-60" : ""}`}>
                  <div className="min-w-0 flex-1">
                    <p className="font-semibold text-ivory">
                      {sool.name}
                      {sool.hidden && <span className="ml-2 rounded-pill border border-amber px-2 py-0.5 text-xs text-amber">{ADMIN.hiddenBadge}</span>}
                    </p>
                    <p className="text-sm text-ash">
                      {[sool.id, sool.kind, formatSpec(sool.abv, sool.volume_ml), sool.brewery].filter(Boolean).join(" · ")}
                    </p>
                  </div>
                  <button
                    type="button"
                    className={`${nightChip(false)} !min-h-9 !text-xs`}
                    onClick={() => {
                      setEditing({ id: sool.id, form: formFromSool(sool), name: sool.name });
                      setMessage(null);
                      window.scrollTo({ top: 0, behavior: "smooth" });
                    }}
                  >
                    {ADMIN.edit}
                  </button>
                  <button type="button" className={`${nightChip(false)} !min-h-9 !text-xs`} onClick={() => toggleHidden(sool)}>
                    {sool.hidden ? ADMIN.restore : ADMIN.hide}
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

const FIELD_ORDER: (keyof SoolForm)[] = ["name", "kind", "abv", "volume_ml", "brewery", "phone", "address", "homepage", "lat", "lng"];
const LONG_FIELDS: (keyof SoolForm)[] = ["intro", "feature", "awards"];

function SoolEditor({
  title,
  initial,
  onSave,
  onCancel,
}: {
  title: string;
  initial: SoolForm;
  onSave: (input: SoolInput) => Promise<string | null>;
  onCancel: () => void;
}) {
  const [form, setForm] = useState(initial);
  const [errors, setErrors] = useState<Partial<Record<keyof SoolForm, string>>>({});
  const [saving, setSaving] = useState(false);
  const [serverError, setServerError] = useState<string | null>(null);

  async function submit(event: FormEvent) {
    event.preventDefault();
    const result = parseForm(form);
    if ("errors" in result) {
      setErrors(result.errors);
      return;
    }
    setErrors({});
    setSaving(true);
    setServerError(await onSave(result.input));
    setSaving(false);
  }

  const field = (key: keyof SoolForm, long = false) => (
    <div key={key} className={long ? "space-y-1 md:col-span-2" : "space-y-1"}>
      <label htmlFor={`sool-${key}`} className="block text-sm text-ivory-muted">
        {ADMIN.fields[key]}
      </label>
      {long ? (
        <textarea
          id={`sool-${key}`}
          rows={key === "awards" ? 3 : 4}
          value={form[key]}
          onChange={(e) => setForm({ ...form, [key]: e.target.value })}
          aria-invalid={!!errors[key]}
          className="w-full rounded-soft border border-night-line bg-night p-4 text-sm text-ivory focus:border-amber focus:outline-none"
        />
      ) : (
        <input
          id={`sool-${key}`}
          value={form[key]}
          inputMode={["abv", "volume_ml", "lat", "lng"].includes(key) ? "decimal" : undefined}
          onChange={(e) => setForm({ ...form, [key]: e.target.value })}
          aria-invalid={!!errors[key]}
          className={input}
        />
      )}
      {errors[key] && <p className="text-sm text-amber">{errors[key]}</p>}
    </div>
  );

  return (
    <form onSubmit={submit} className="space-y-5 rounded-soft border border-amber bg-night-card p-6" aria-label={title}>
      <h2 className="font-title text-xl font-bold">{title}</h2>
      <div className="grid gap-4 md:grid-cols-2">
        {FIELD_ORDER.map((key) => field(key))}
        {LONG_FIELDS.map((key) => field(key, true))}
      </div>
      <p className="text-xs text-ash">{ADMIN.englishNote}</p>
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
