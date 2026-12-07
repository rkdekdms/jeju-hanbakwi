// 관리자 모드(술 고치기 · 숨기기)의 자료 모양과 순수 함수. 상태는 hooks/useAdmin.ts, 화면은 AdminSools.tsx 가 맡습니다.
// 서버 규칙(docs/api.md "관리자")과 같은 검사를 화면에서도 먼저 해서, 보내기 전에 무엇이 틀렸는지 알려 줍니다.
import type { CursorPage } from "./paging";
import type { Sool } from "./sool";

/** 관리자 비밀번호를 이 탭(sessionStorage)에만 두는 이름. 탭을 닫으면 사라져 남의 PC 에 남지 않습니다. */
export const ADMIN_PASSWORD_KEY = "tamra-admin-password";

export type AdminSool = Sool & { hidden: boolean };
export type AdminSoolList = CursorPage<AdminSool>;
export type AdminStatus = "all" | "visible" | "hidden";

/** 서버에 보내는 술(SoolInput) */
export type SoolInput = {
  name: string;
  kind: string;
  abv: number | null;
  volume_ml: number | null;
  intro: string;
  feature: string;
  brewery: string;
  address: string;
  homepage: string;
  phone: string;
  awards: string[];
  lat: number | null;
  lng: number | null;
};

/** 입력칸 값. 숫자칸도 글로 들고 있다가 보낼 때 바꿉니다(빈칸 = 모름). 수상은 한 줄에 하나. */
export type SoolForm = Record<Exclude<keyof SoolInput, "awards">, string> & { awards: string };

export const EMPTY_FORM: SoolForm = {
  name: "", kind: "", abv: "", volume_ml: "", intro: "", feature: "", brewery: "",
  address: "", homepage: "", phone: "", awards: "", lat: "", lng: "",
};

const text = (n: number | null) => (n === null ? "" : String(n));

/** 고칠 술을 입력칸 값으로 */
export function formFromSool(sool: Sool): SoolForm {
  return {
    name: sool.name, kind: sool.kind, abv: text(sool.abv), volume_ml: text(sool.volume_ml),
    intro: sool.intro, feature: sool.feature, brewery: sool.brewery, address: sool.address,
    homepage: sool.homepage, phone: sool.phone ?? "", awards: sool.awards.join("\n"),
    lat: text(sool.lat), lng: text(sool.lng),
  };
}

type Range = { min: number; max: number; integer?: boolean };
const RANGES: Partial<Record<keyof SoolForm, Range>> = {
  abv: { min: 0, max: 100 },
  volume_ml: { min: 1, max: 20000, integer: true },
  lat: { min: -90, max: 90 },
  lng: { min: -180, max: 180 },
};

/**
 * 입력칸 값을 검사해 서버에 보낼 모양으로 바꿉니다.
 * 틀린 칸이 있으면 { errors: {칸: 까닭} }, 없으면 { input }.
 */
export function parseForm(form: SoolForm): { input: SoolInput } | { errors: Partial<Record<keyof SoolForm, string>> } {
  const errors: Partial<Record<keyof SoolForm, string>> = {};
  const required = (key: "name" | "kind" | "brewery", max: number) => {
    const value = form[key].trim();
    if (!value) errors[key] = "꼭 적어 주세요.";
    else if (value.length > max) errors[key] = `${max}자까지예요.`;
    return value;
  };
  const number = (key: keyof typeof RANGES): number | null => {
    const raw = form[key].trim();
    if (!raw) return null;
    const value = Number(raw);
    const range = RANGES[key]!;
    if (!Number.isFinite(value) || value < range.min || value > range.max || (range.integer && !Number.isInteger(value))) {
      errors[key] = `${range.min}~${range.max} 사이 ${range.integer ? "정수" : "숫자"}로 적어 주세요.`;
      return null;
    }
    return value;
  };

  const homepage = form.homepage.trim();
  if (homepage && !/^https?:\/\/\S+$/.test(homepage)) errors.homepage = "http:// 또는 https:// 로 시작해야 해요.";
  const phone = form.phone.trim();
  if (!/^[0-9+\-() ]*$/.test(phone)) errors.phone = "숫자와 + - ( ) 만 쓸 수 있어요.";
  const awards = form.awards.split("\n").map((a) => a.trim()).filter(Boolean);
  if (awards.length > 30 || awards.some((a) => a.length > 100)) errors.awards = "30줄까지, 한 줄은 100자까지예요.";

  const input: SoolInput = {
    name: required("name", 60),
    kind: required("kind", 30),
    brewery: required("brewery", 60),
    abv: number("abv"),
    volume_ml: number("volume_ml"),
    lat: number("lat"),
    lng: number("lng"),
    intro: form.intro.trim(),
    feature: form.feature.trim(),
    address: form.address.trim(),
    homepage,
    phone,
    awards,
  };
  return Object.keys(errors).length ? { errors } : { input };
}
