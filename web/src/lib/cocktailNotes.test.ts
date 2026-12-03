import { describe, expect, it } from "vitest";
import { COCKTAILS } from "./cocktails";
import {
  EMPTY_DRAFT,
  NOTE_LIMITS,
  draftFromRecipe,
  draftOf,
  noteSoolOptions,
  parseNotes,
  recipeFor,
  removeNote,
  saveNote,
  validateDraft,
  type CocktailNote,
  type NoteDraft,
} from "./cocktailNotes";

const draft: NoteDraft = {
  soolId: "jeju-030",
  soolName: "고소리술",
  name: "  나의 토닉  ",
  ingredients: "고소리술 1\n토닉워터 2",
  memo: "",
  rating: 4,
};
const opts = { now: "2026-12-03T00:00:00.000Z", newId: "n1" };

describe("validateDraft", () => {
  it("바탕 술 · 이름 · 재료는 꼭 채워야 한다(빈칸만 있으면 빈 것)", () => {
    expect(validateDraft(EMPTY_DRAFT)).toBe("sool");
    expect(validateDraft({ ...draft, name: "   " })).toBe("name");
    expect(validateDraft({ ...draft, ingredients: "\n " })).toBe("ingredients");
    expect(validateDraft(draft)).toBeNull();
  });
});

describe("saveNote", () => {
  it("새 노트는 빈칸을 지워 맨 앞에 넣고, 한도보다 긴 글은 자른다", () => {
    const first = saveNote([], draft, opts);
    expect("notes" in first && first.notes[0]).toMatchObject({ id: "n1", name: "나의 토닉", createdAt: opts.now, rating: 4 });
    const long = saveNote([], { ...draft, memo: "가".repeat(500) }, { ...opts, newId: "n2" });
    expect("notes" in long && long.notes[0].memo).toHaveLength(NOTE_LIMITS.memo);
  });

  it("id 를 주면 그 노트만 고치고 처음 적은 날은 그대로", () => {
    const a = saveNote([], draft, opts);
    if (!("notes" in a)) throw new Error();
    const b = saveNote(a.notes, { ...draft, name: "고친 이름", rating: 9 }, { id: "n1", now: "later", newId: "x" });
    expect("notes" in b && b.notes).toEqual([{ ...a.notes[0], name: "고친 이름", rating: 5 }]);
  });

  it("빈 칸이 있거나 50개가 차면 저장하지 않는다", () => {
    expect(saveNote([], { ...draft, soolId: "" }, opts)).toEqual({ error: "sool" });
    const full = Array.from({ length: NOTE_LIMITS.count }, (_, i) => ({ ...draft, id: `n${i}`, createdAt: "" }));
    expect(saveNote(full, draft, { ...opts, newId: "new" })).toEqual({ error: "full" });
  });

  it("removeNote: 그 노트만 뺀다", () => {
    const notes = [{ id: "a" }, { id: "b" }] as CocktailNote[];
    expect(removeNote(notes, "a").map((n) => n.id)).toEqual(["b"]);
  });
});

describe("parseNotes", () => {
  it("비었거나 깨진 값은 빈 목록, 모양이 틀린 항목은 버리고 별점은 0~5 로", () => {
    expect(parseNotes(null)).toEqual([]);
    expect(parseNotes("{깨짐")).toEqual([]);
    expect(parseNotes('{"a":1}')).toEqual([]);
    const raw = JSON.stringify([{ id: "a", soolId: "jeju-030", name: "이름", rating: 7 }, { id: "b" }, "글", null]);
    expect(parseNotes(raw)).toEqual([
      { id: "a", soolId: "jeju-030", soolName: "", name: "이름", ingredients: "", memo: "", rating: 5, createdAt: "" },
    ]);
  });
});

describe("레시피를 시작점으로", () => {
  it("그 술의 홈 칵테일이 있으면 이름 · 재료를 채우고, 없으면 undefined", () => {
    const c = recipeFor("jeju-030", COCKTAILS)!;
    expect(c.name).toBe("고소리 토닉");
    expect(draftFromRecipe(draft, c)).toMatchObject({ soolId: "jeju-030", name: "고소리 토닉", ingredients: c.ingredients.join("\n") });
    expect(recipeFor("jeju-001", COCKTAILS)).toBeUndefined();
  });

  it("draftOf: 저장된 노트를 고치기 칸으로", () => {
    const a = saveNote([], draft, opts);
    if (!("notes" in a)) throw new Error();
    expect(draftOf(a.notes[0])).toEqual({ ...draft, name: "나의 토닉" });
  });
});

describe("noteSoolOptions", () => {
  it("서버 목록이 있으면 그 목록, 없으면 홈 칵테일의 바탕 술로", () => {
    expect(noteSoolOptions([{ id: "jeju-001", name: "술", brewery: "양조장" }], COCKTAILS)).toEqual([
      { id: "jeju-001", name: "술 · 양조장" },
    ]);
    expect(noteSoolOptions(null, COCKTAILS)).toHaveLength(COCKTAILS.length);
    expect(noteSoolOptions([], COCKTAILS)[0]).toEqual({ id: COCKTAILS[0].soolId, name: COCKTAILS[0].soolName });
  });
});
