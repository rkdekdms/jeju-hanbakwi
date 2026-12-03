// 내 칵테일 노트 계산(순수 함수). 저장은 hooks/useCocktailNotes.ts 가 브라우저(localStorage)에 합니다.
// 로그인이 없는 사이트라 즐겨찾기처럼 이 브라우저에만 둡니다. 남에게 보여 주지 않는 나만의 기록입니다
// (확인되지 않은 배합을 "추천"으로 퍼뜨리지 않으려고). 바탕 술은 우리 목록(공공데이터 40가지)에서만 고릅니다.
// 앱(cocktail_notes.dart)과 같은 규칙입니다. 한쪽을 고치면 다른 쪽도 고칩니다.
import type { Cocktail } from "./cocktails";

export const NOTES_KEY = "tamra-cocktail-notes";

/** 글자 수 · 개수 한도. 브라우저 저장소가 작고, 카드가 너무 길어지지 않게 합니다. */
export const NOTE_LIMITS = { name: 30, ingredients: 300, memo: 300, count: 50 } as const;

export type CocktailNote = {
  id: string;
  soolId: string; // 바탕 술 id(목록의 jeju-0NN)
  soolName: string; // 적을 때의 바탕 술 이름(서버가 꺼져 있어도 카드에 보이도록 함께 저장)
  name: string; // 내가 붙인 이름
  ingredients: string; // 재료와 비율(줄마다 하나)
  memo: string;
  rating: number; // 내 별점 0~5 (0 = 안 매김)
  createdAt: string; // 처음 적은 날(ISO)
};

/** 입력 칸의 값(아직 저장 전) */
export type NoteDraft = Pick<CocktailNote, "soolId" | "soolName" | "name" | "ingredients" | "memo" | "rating">;

export const EMPTY_DRAFT: NoteDraft = { soolId: "", soolName: "", name: "", ingredients: "", memo: "", rating: 0 };

/** 저장할 수 없는 이유. null 이면 저장해도 됩니다. */
export type NoteError = "sool" | "name" | "ingredients" | "full";

const clampRating = (n: unknown) => (typeof n === "number" && Number.isFinite(n) ? Math.min(5, Math.max(0, Math.round(n))) : 0);

/** 저장된 글을 노트 목록으로. 비었거나 깨진 값 · 모양이 틀린 항목은 버립니다(사이트는 계속 동작). */
export function parseNotes(raw: string | null): CocktailNote[] {
  if (!raw) return [];
  try {
    const value: unknown = JSON.parse(raw);
    if (!Array.isArray(value)) return [];
    const str = (v: unknown) => (typeof v === "string" ? v : "");
    return value
      .filter((v): v is Record<string, unknown> => typeof v === "object" && v !== null)
      .map((v) => ({
        id: str(v.id),
        soolId: str(v.soolId),
        soolName: str(v.soolName),
        name: str(v.name),
        ingredients: str(v.ingredients),
        memo: str(v.memo),
        rating: clampRating(v.rating),
        createdAt: str(v.createdAt),
      }))
      .filter((n) => n.id && n.soolId && n.name);
  } catch {
    return [];
  }
}

/** 앞뒤 빈칸을 지우고 한도까지만 남깁니다. */
export function normalizeDraft(d: NoteDraft): NoteDraft {
  return {
    soolId: d.soolId.trim(),
    soolName: d.soolName.trim(),
    name: d.name.trim().slice(0, NOTE_LIMITS.name),
    ingredients: d.ingredients.trim().slice(0, NOTE_LIMITS.ingredients),
    memo: d.memo.trim().slice(0, NOTE_LIMITS.memo),
    rating: clampRating(d.rating),
  };
}

/** 꼭 채워야 하는 칸: 바탕 술 · 이름 · 재료. */
export function validateDraft(d: NoteDraft): NoteError | null {
  const n = normalizeDraft(d);
  if (!n.soolId) return "sool";
  if (!n.name) return "name";
  if (!n.ingredients) return "ingredients";
  return null;
}

/**
 * 새로 적거나(id 없음) 고친(id 있음) 노트를 넣은 새 목록. 새 노트는 맨 앞에 둡니다.
 * 저장할 수 없으면 { error } 를 돌려주고 목록은 그대로입니다.
 */
export function saveNote(
  notes: readonly CocktailNote[],
  draft: NoteDraft,
  opts: { id?: string; now: string; newId: string },
): { notes: CocktailNote[] } | { error: NoteError } {
  const error = validateDraft(draft);
  if (error) return { error };
  const d = normalizeDraft(draft);
  const old = opts.id ? notes.find((n) => n.id === opts.id) : undefined;
  if (old) return { notes: notes.map((n) => (n.id === old.id ? { ...old, ...d } : n)) };
  if (notes.length >= NOTE_LIMITS.count) return { error: "full" };
  return { notes: [{ ...d, id: opts.newId, createdAt: opts.now }, ...notes] };
}

export function removeNote(notes: readonly CocktailNote[], id: string): CocktailNote[] {
  return notes.filter((n) => n.id !== id);
}

/** 그 술로 만드는 홈 칵테일 레시피(있으면). "이 배합에서 시작하기"에 씁니다. */
export function recipeFor(soolId: string, cocktails: readonly Cocktail[]): Cocktail | undefined {
  return cocktails.find((c) => c.soolId === soolId);
}

/** 기존 레시피를 시작점으로 채운 입력 값(바탕 술은 그대로 두고 이름 · 재료만 채움). */
export function draftFromRecipe(draft: NoteDraft, c: Cocktail): NoteDraft {
  return { ...draft, name: c.name.slice(0, NOTE_LIMITS.name), ingredients: c.ingredients.join("\n") };
}

/** 저장된 노트를 고치기 칸에 옮긴 값 */
export function draftOf(n: CocktailNote): NoteDraft {
  return { soolId: n.soolId, soolName: n.soolName, name: n.name, ingredients: n.ingredients, memo: n.memo, rating: n.rating };
}

/**
 * 바탕 술 고르기 칸의 선택지. 서버 목록(40가지)이 있으면 그것을, 꺼져 있거나 불러오는 중이면
 * 홈 칵테일의 바탕 술만으로 대신합니다(서버가 없어도 노트는 적을 수 있게).
 */
export function noteSoolOptions(
  sools: readonly { id: string; name: string; brewery: string }[] | null,
  cocktails: readonly Cocktail[],
): { id: string; name: string }[] {
  if (sools?.length) return sools.map((s) => ({ id: s.id, name: `${s.name} · ${s.brewery}` }));
  return cocktails.map((c) => ({ id: c.soolId, name: c.soolName }));
}
