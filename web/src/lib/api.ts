// 서버(FastAPI)와 통하는 유일한 문입니다.
// 화면은 fetch 를 직접 부르지 않고 여기 함수만 씁니다. 주소·응답 모양은 docs/api.md 를 따릅니다.
import { TAMRA } from "./brand";
import { textFor, type Lang } from "./lang";
import type { AdminSool, AdminSoolList, AdminStatus, SoolInput } from "./admin";
import type { AiAction, AiPlan, AiResult } from "./adminAi";
import type { AdminExperience, AdminExperienceList, ExperienceInput } from "./adminExperiences";
import { PAGE_SIZE } from "./paging";
import type { ChatLine, SoolChatReply } from "./chat";
import type { ExperienceList, ExperiencePlace } from "./experiences";
import type { Sool, SoolList, SoolPairing, SoolTasteResult, TasteAnswers } from "./sool";

// 서버 주소. web/.env.local 의 NEXT_PUBLIC_API_URL 로 바꿀 수 있고, 비어 있으면 로컬 서버를 씁니다.
export const API_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000").replace(/\/$/, "");

/** 서버가 오류를 돌려줬거나 서버에 닿지 못했을 때 던지는 오류. status 0 = 닿지 못함. */
export class ApiError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.name = "ApiError";
    this.status = status;
  }
}

/**
 * 화면에 보여 줄 오류 문구. 서버가 준 자세한 글은 한국어뿐이라, 영어 화면에서는 상태 번호로 만든 글을 씁니다.
 * 오류를 글이 아닌 그대로 들고 있다가 그릴 때 부르면, 언어를 바꿔도 오류 글이 따라 바뀝니다.
 */
export function errorMessage(error: unknown, lang: Lang = "ko"): string {
  const t = textFor(lang);
  if (!(error instanceof ApiError)) return t.errorUnknown;
  if (error.status === 0) return t.errorOffline;
  return lang === "ko" ? error.message : t.errorServer(error.status);
}

/**
 * /sools… 주소에 붙일 쿼리를 만듭니다. 영어일 때만 lang=en 을 붙입니다(서버 기본값이 ko 라 한국어 주소는 예전과 같게).
 * 예: soolsPath("/sools/pairing", { food: "삼겹살" }, "en") → "/sools/pairing?food=%EC%82%BC...&lang=en"
 */
export function soolsPath(path: string, params: Record<string, string>, lang: Lang): string {
  const query = new URLSearchParams(params);
  if (lang !== "ko") query.set("lang", lang);
  const text = query.toString();
  return text ? `${path}?${text}` : path;
}

// body 를 주면 JSON 으로 보냅니다. method 를 안 주면 body 가 있을 때 POST, 없을 때 GET.
async function request<T>(path: string, headers: Record<string, string> = {}, body?: unknown, method?: string): Promise<T> {
  let res: Response;
  try {
    res = await fetch(
      `${API_URL}${path}`,
      body === undefined
        ? { method: method ?? "GET", headers }
        : { method: method ?? "POST", headers: { ...headers, "Content-Type": "application/json" }, body: JSON.stringify(body) },
    );
  } catch {
    // 서버가 꺼져 있으면 fetch 자체가 실패합니다. 화면이 죽지 않도록 알아볼 수 있는 오류(status 0)로 바꿉니다.
    throw new ApiError(0, TAMRA.errorOffline);
  }
  if (!res.ok) {
    const error = await res.json().catch(() => null);
    const detail = typeof error?.detail === "string" ? error.detail : TAMRA.errorServer(res.status);
    throw new ApiError(res.status, detail);
  }
  return (await res.json()) as T;
}

/** 경험하기 주소. slug 가 없으면 목록, 있으면 곳 하나. 영어일 때만 lang=en. */
export function experiencesPath(slug: string | null, lang: Lang): string {
  return soolsPath(slug === null ? "/experiences" : `/experiences/${encodeURIComponent(slug)}`, {}, lang);
}

/** 체험하는 곳 전부 (GET /experiences) */
export function getExperiences(lang: Lang): Promise<ExperienceList> {
  return request<ExperienceList>(experiencesPath(null, lang));
}

/** 체험하는 곳 하나 (GET /experiences/{slug}). 없거나 숨긴 곳은 ApiError(404) */
export function getExperience(slug: string, lang: Lang): Promise<ExperiencePlace> {
  return request<ExperiencePlace>(experiencesPath(slug, lang));
}

/** 제주의 술 전부 (GET /sools) */
export function getSools(lang: Lang): Promise<SoolList> {
  return request<SoolList>(soolsPath("/sools", {}, lang));
}

/** AI 횟수를 세는 기기 번호와 내 API 키(있으면). 둘 다 헤더로 보냅니다(주소에 키가 남지 않게). */
export type AiAuth = { deviceId: string | null; apiKey: string | null };

export function aiHeaders({ deviceId, apiKey }: AiAuth): Record<string, string> {
  const headers: Record<string, string> = {};
  if (deviceId) headers["X-Device-Id"] = deviceId;
  if (apiKey) headers["X-Gemini-Key"] = apiKey;
  return headers;
}

/** 음식에 어울리는 술 (GET /sools/pairing?food=). 음식 이름은 normalizeFood 로 다듬어서 넘깁니다. */
export function getPairing(food: string, lang: Lang, auth: AiAuth = { deviceId: null, apiKey: null }): Promise<SoolPairing> {
  return request<SoolPairing>(soolsPath("/sools/pairing", { food }, lang), aiHeaders(auth));
}

/** 선물로 어울리는 술 (GET /sools/gift?wish=). 음식 추천과 같은 무료 횟수 · 자기 키 규칙을 씁니다. */
export function getGift(wish: string, lang: Lang, auth: AiAuth = { deviceId: null, apiKey: null }): Promise<SoolPairing> {
  return request<SoolPairing>(soolsPath("/sools/gift", { wish }, lang), aiHeaders(auth));
}

/** 취향으로 고른 술 (GET /sools/taste?strength=&taste=&scent=) */
export function getTaste(answers: TasteAnswers, lang: Lang): Promise<SoolTasteResult> {
  return request<SoolTasteResult>(soolsPath("/sools/taste", answers, lang));
}

/** 술 하나 (GET /sools/{id}). 없으면 ApiError(404). */
export function getSool(id: string, lang: Lang): Promise<Sool> {
  return request<Sool>(soolsPath(`/sools/${encodeURIComponent(id)}`, {}, lang));
}

/** 술 안내 챗봇 (POST /sools/chat). messages 는 historyForServer 로 다듬어서 넘깁니다. */
export function postChat(messages: ChatLine[], lang: Lang, auth: AiAuth = { deviceId: null, apiKey: null }): Promise<SoolChatReply> {
  return request<SoolChatReply>(soolsPath("/sools/chat", {}, lang), aiHeaders(auth), { messages });
}

// ---- 관리자 (docs/api.md "관리자"). 비밀번호는 X-Admin-Password 헤더로만 보냅니다(주소에 남지 않게). ----

const admin = (password: string) => ({ "X-Admin-Password": password });

/** 비밀번호 확인 (GET /admin/check). 틀리면 ApiError(401). */
export function adminCheck(password: string): Promise<{ ok: boolean }> {
  return request("/admin/check", admin(password));
}

/** 찾기 주소의 쿼리. cursor 는 앞 응답의 next_cursor(처음 쪽은 null) */
function listQuery(q: string, status: AdminStatus, cursor: string | null, limit: number): URLSearchParams {
  const query = new URLSearchParams({ status, limit: String(limit) });
  if (q.trim()) query.set("q", q.trim());
  if (cursor) query.set("cursor", cursor);
  return query;
}

/** 술 찾기 — 숨긴 술 포함, limit 개씩 (GET /admin/sools?q=&status=&cursor=&limit=) */
export function adminListSools(password: string, q: string, status: AdminStatus, cursor: string | null = null, limit = PAGE_SIZE): Promise<AdminSoolList> {
  return request(`/admin/sools?${listQuery(q, status, cursor, limit)}`, admin(password));
}

/** 술 넣기 (POST) · 고치기 (PUT) */
export function adminSaveSool(password: string, input: SoolInput, id: string | null): Promise<AdminSool> {
  return id
    ? request(`/admin/sools/${encodeURIComponent(id)}`, admin(password), input, "PUT")
    : request("/admin/sools", admin(password), input);
}

/** 숨기기 (DELETE) · 되살리기 (POST …/restore) */
export function adminSetHidden(password: string, id: string, hidden: boolean): Promise<AdminSool> {
  const path = `/admin/sools/${encodeURIComponent(id)}`;
  return hidden ? request(path, admin(password), undefined, "DELETE") : request(`${path}/restore`, admin(password), {});
}

/** 체험하는 곳 찾기 — 숨긴 곳 포함, limit 개씩 (GET /admin/experiences?q=&status=&cursor=&limit=) */
export function adminListExperiences(
  password: string,
  q: string,
  status: AdminStatus,
  cursor: string | null = null,
  limit = PAGE_SIZE,
): Promise<AdminExperienceList> {
  return request(`/admin/experiences?${listQuery(q, status, cursor, limit)}`, admin(password));
}

/** 체험하는 곳 넣기 (POST, slug 포함) · 고치기 (PUT /admin/experiences/{slug}) */
export function adminSaveExperience(password: string, input: ExperienceInput, slug: string | null): Promise<AdminExperience> {
  return slug
    ? request(`/admin/experiences/${encodeURIComponent(slug)}`, admin(password), input, "PUT")
    : request("/admin/experiences", admin(password), input);
}

/** 체험하는 곳 숨기기 (DELETE) · 되살리기 (POST …/restore) */
export function adminSetExperienceHidden(password: string, slug: string, hidden: boolean): Promise<AdminExperience> {
  const path = `/admin/experiences/${encodeURIComponent(slug)}`;
  return hidden ? request(path, admin(password), undefined, "DELETE") : request(`${path}/restore`, admin(password), {});
}

/** 관리자 AI: 말을 일 목록으로 (POST /admin/ai/plan). DB 는 바뀌지 않습니다. */
export function adminAiPlan(password: string, message: string): Promise<AiPlan> {
  return request("/admin/ai/plan", admin(password), { message });
}

/** 관리자 AI: 확인한 일 반영 (POST /admin/ai/apply) */
export function adminAiApply(password: string, actions: AiAction[]): Promise<{ results: AiResult[] }> {
  return request("/admin/ai/apply", admin(password), { actions });
}
