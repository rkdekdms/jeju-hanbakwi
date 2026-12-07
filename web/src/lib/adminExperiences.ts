// 관리자 모드 > 경험하기 체험(체험하는 곳 넣기 · 고치기)의 자료 모양과 순수 함수.
// 상태는 hooks/useAdminExperiences.ts, 화면은 AdminExperiences.tsx 가 맡습니다.
// 서버 규칙(docs/api.md "관리자: 경험하기 체험")과 같은 검사를 화면에서도 먼저 해서, 보내기 전에 무엇이 틀렸는지 알려 줍니다.
import type { ExperiencePlace, ExperienceProgram } from "./experiences";
import type { CursorPage } from "./paging";

export type AdminExperience = ExperiencePlace & { hidden: boolean };
export type AdminExperienceList = CursorPage<AdminExperience>;

/** 서버에 보내는 곳(ExperienceInput). 넣을 때만 slug 를 함께 보냅니다. 사진 · 편의 정보는 여기서 고치지 않습니다. */
export type ExperienceInput = {
  slug?: string;
  name: string;
  area: string;
  kinds: string[];
  intro: string;
  address: string;
  contact: string;
  booking: string;
  homepage: string;
  instagram: string;
  source: string;
  checked: string;
  programs: ExperienceProgram[];
};

/** 입력칸 값. 꼬리표는 한 줄에 하나. 프로그램은 칸 묶음 여러 개. */
export type ProgramForm = ExperienceProgram;
export type ExperienceForm = Omit<ExperienceInput, "kinds" | "programs" | "slug"> & {
  slug: string;
  kinds: string;
  programs: ProgramForm[];
};
export type ExperienceErrors = Record<string, string>; // 칸 이름(프로그램은 "programs.0.title") → 까닭

export const EMPTY_PROGRAM: ProgramForm = { title: "", what: "", duration: "", price: "", booking: "", contact: "" };

export const EMPTY_EXPERIENCE_FORM: ExperienceForm = {
  slug: "", name: "", area: "", kinds: "", intro: "", address: "", contact: "", booking: "",
  homepage: "", instagram: "", source: "", checked: "", programs: [EMPTY_PROGRAM],
};

/** 고칠 곳을 입력칸 값으로 */
export function formFromPlace(place: ExperiencePlace): ExperienceForm {
  return {
    slug: place.slug, name: place.name, area: place.area, kinds: place.kinds.join("\n"), intro: place.intro,
    address: place.address, contact: place.contact, booking: place.booking, homepage: place.homepage,
    instagram: place.instagram, source: place.source, checked: place.checked,
    programs: place.programs.length ? place.programs.map((p) => ({ ...p })) : [EMPTY_PROGRAM],
  };
}

const URL_RE = /^https?:\/\/\S+$/;
const PHONE_RE = /^[0-9+\-() ]*$/;
const PHONE_ERROR = "숫자와 + - ( ) 만 쓸 수 있어요.";

/**
 * 입력칸 값을 검사해 서버에 보낼 모양으로 바꿉니다. isNew 면 slug 도 검사해 함께 보냅니다.
 * 틀린 칸이 있으면 { errors }, 없으면 { input }.
 */
export function parseExperienceForm(form: ExperienceForm, isNew: boolean): { input: ExperienceInput } | { errors: ExperienceErrors } {
  const errors: ExperienceErrors = {};
  const t = (v: string) => v.trim();
  const limit = (key: string, value: string, max: number) => {
    if (value.length > max) errors[key] = `${max}자까지예요.`;
    return value;
  };
  const url = (key: "homepage" | "instagram" | "source") => {
    const value = t(form[key]);
    if (value && !URL_RE.test(value)) errors[key] = "http:// 또는 https:// 로 시작해야 해요.";
    return value;
  };

  const slug = t(form.slug);
  if (isNew && !/^[a-z0-9][a-z0-9-]{1,39}$/.test(slug)) errors.slug = "영문 소문자 · 숫자 · - 로 2~40자(예: hallim-brewery).";
  const name = t(form.name);
  if (!name) errors.name = "꼭 적어 주세요.";
  limit("name", name, 60);
  const contact = t(form.contact);
  if (!PHONE_RE.test(contact)) errors.contact = PHONE_ERROR;
  const checked = t(form.checked);
  if (checked && !/^\d{4}-\d{2}-\d{2}$/.test(checked)) errors.checked = "2026-12-07 처럼 적어 주세요.";
  const kinds = form.kinds.split("\n").map(t).filter(Boolean);
  if (kinds.length > 10 || kinds.some((k) => k.length > 30)) errors.kinds = "10줄까지, 한 줄은 30자까지예요.";

  // 오류 이름의 번호(programs.0.title)는 화면의 칸 묶음 차례와 같게, 빈 묶음을 버리기 전에 붙입니다.
  const programs: ProgramForm[] = [];
  form.programs.forEach((raw, i) => {
    const p = { title: t(raw.title), what: t(raw.what), duration: t(raw.duration), price: t(raw.price), booking: t(raw.booking), contact: t(raw.contact) };
    if (!Object.values(p).some(Boolean)) return; // 모든 칸이 빈 묶음은 실수로 더한 것이라 버립니다.
    if (!p.title) errors[`programs.${i}.title`] = "꼭 적어 주세요.";
    limit(`programs.${i}.title`, p.title, 60);
    if (!PHONE_RE.test(p.contact)) errors[`programs.${i}.contact`] = PHONE_ERROR;
    programs.push(p);
  });
  if (programs.length === 0) errors.programs = "프로그램을 하나 이상 적어 주세요.";
  if (programs.length > 20) errors.programs = "프로그램은 20개까지예요.";

  const input: ExperienceInput = {
    ...(isNew ? { slug } : {}),
    name,
    area: limit("area", t(form.area), 60),
    kinds,
    intro: limit("intro", t(form.intro), 500),
    address: limit("address", t(form.address), 200),
    contact,
    booking: limit("booking", t(form.booking), 300),
    homepage: url("homepage"),
    instagram: url("instagram"),
    source: url("source"),
    checked,
    programs,
  };
  return Object.keys(errors).length ? { errors } : { input };
}
