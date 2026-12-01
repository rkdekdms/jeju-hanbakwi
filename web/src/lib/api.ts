// 서버(FastAPI)와 통하는 유일한 문입니다.
// 화면은 fetch 를 직접 부르지 않고 여기 함수만 씁니다. 주소·응답 모양은 docs/api.md 를 따릅니다.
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

/** 화면에 보여 줄 오류 문구 */
export function errorMessage(error: unknown): string {
  if (error instanceof ApiError) return error.message;
  return "알 수 없는 오류가 났어요. 잠시 뒤 다시 시도해 주세요.";
}

async function request<T>(path: string): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`${API_URL}${path}`);
  } catch {
    // 서버가 꺼져 있으면 fetch 자체가 실패합니다. 화면이 죽지 않도록 알아볼 수 있는 오류로 바꿉니다.
    throw new ApiError(0, "서버에 연결할 수 없어요. 서버가 켜져 있는지 확인해 주세요.");
  }
  if (!res.ok) {
    const body = await res.json().catch(() => null);
    const detail = typeof body?.detail === "string" ? body.detail : `서버 오류 (${res.status})`;
    throw new ApiError(res.status, detail);
  }
  return (await res.json()) as T;
}

/** 제주의 술 전부 (GET /sools) */
export function getSools(): Promise<SoolList> {
  return request<SoolList>("/sools");
}

/** 음식에 어울리는 술 (GET /sools/pairing?food=). 음식 이름은 normalizeFood 로 다듬어서 넘깁니다. */
export function getPairing(food: string): Promise<SoolPairing> {
  return request<SoolPairing>(`/sools/pairing?food=${encodeURIComponent(food)}`);
}

/** 취향으로 고른 술 (GET /sools/taste?strength=&taste=&scent=) */
export function getTaste(answers: TasteAnswers): Promise<SoolTasteResult> {
  const query = new URLSearchParams(answers).toString();
  return request<SoolTasteResult>(`/sools/taste?${query}`);
}

/** 술 하나 (GET /sools/{id}). 없으면 ApiError(404). */
export function getSool(id: string): Promise<Sool> {
  return request<Sool>(`/sools/${encodeURIComponent(id)}`);
}
