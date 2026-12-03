import { describe, expect, it } from "vitest";
import { COCKTAILS, COCKTAILS_EN } from "./cocktails";
import { EMPTY_PICK, RECIPE_MIX, glassLook, isComplete, mixResult, type Finish, type Mixer } from "./cocktailMix";

// 레시피 재료 글에 꼭 들어 있어야 하는 낱말(정답 표가 레시피와 어긋나지 않았는지 보려고)
const MIXER_WORD: Record<Mixer, string> = { tonic: "토닉", soda: "탄산수", juice: "주스", milk: "우유" };
const FINISH_WORD: Record<Finish, string> = { lemon: "레몬", tangerine: "귤", grenadine: "석류", honey: "꿀", ice: "얼음" };

describe("RECIPE_MIX", () => {
  it("6가지 레시피마다 정답 조합이 있고, 재료 글과 맞는다", () => {
    expect(Object.keys(RECIPE_MIX).sort()).toEqual(COCKTAILS.map((c) => c.soolId).sort());
    for (const c of COCKTAILS) {
      const mix = RECIPE_MIX[c.soolId];
      const rest = c.ingredients.slice(1).join(" "); // 첫 재료는 바탕 술
      expect(rest, c.name).toContain(MIXER_WORD[mix.mixer]);
      expect(rest, c.name).toContain(FINISH_WORD[mix.finish]);
    }
  });
});

describe("mixResult", () => {
  it("다 고르지 않으면 결과 없음", () => {
    expect(mixResult(EMPTY_PICK, COCKTAILS)).toBeNull();
    expect(mixResult({ soolId: "jeju-030", mixer: "tonic", finish: null }, COCKTAILS)).toBeNull();
    expect(isComplete({ soolId: "jeju-030", mixer: "tonic", finish: "lemon" })).toBe(true);
  });

  it("6가지 정답 조합은 모두 그 레시피 완성", () => {
    for (const c of COCKTAILS) {
      const pick = { soolId: c.soolId, ...RECIPE_MIX[c.soolId] };
      expect(mixResult(pick, COCKTAILS), c.name).toEqual({ kind: "match", cocktail: c });
    }
  });

  it("없는 조합이면 고른 술의 레시피를 가깝다고 안내", () => {
    // 고소리술 + 우유 + 꿀: 섞을 것 · 마무리는 연하 라떼와 같지만 술이 더 중요해 고소리 토닉
    expect(mixResult({ soolId: "jeju-030", mixer: "milk", finish: "honey" }, COCKTAILS)).toEqual({
      kind: "near",
      cocktail: COCKTAILS[0],
    });
  });

  it("영어 목록을 넘기면 영어 레시피가 나온다", () => {
    const r = mixResult({ soolId: "jeju-012", mixer: "milk", finish: "ice" }, COCKTAILS_EN);
    expect(r?.cocktail.name).toBe("Monsoon Coffee Milk");
  });
});

describe("glassLook", () => {
  it("빈 잔 → 술 색 → 섞은 색", () => {
    expect(glassLook(EMPTY_PICK)).toEqual({ liquid: null, bottom: null, garnish: null, level: 0 });
    expect(glassLook({ soolId: "jeju-007", mixer: null, finish: null })).toMatchObject({ liquid: "citrus", level: 0.4 });
    expect(glassLook({ soolId: "jeju-007", mixer: "soda", finish: null }).level).toBe(0.8);
    expect(glassLook({ soolId: "jeju-007", mixer: "soda", finish: null }).liquid).toBe("citrus");
    expect(glassLook({ soolId: "jeju-030", mixer: "juice", finish: null }).liquid).toBe("citrus");
  });

  it("커피술 + 우유는 두 층, 석류 시럽은 아래 노을빛 층", () => {
    expect(glassLook({ soolId: "jeju-012", mixer: "milk", finish: "ice" })).toEqual({
      liquid: "milk",
      bottom: "coffee",
      garnish: "ice",
      level: 0.8,
    });
    expect(glassLook({ soolId: "jeju-002", mixer: "juice", finish: "grenadine" }).bottom).toBe("sunset");
  });

  it("술 없이 섞을 것 · 마무리만 고르면 장식만 있고 잔은 비어 있다(술부터 부어야 함)", () => {
    expect(glassLook({ soolId: null, mixer: "milk", finish: "grenadine" })).toEqual({
      liquid: null,
      bottom: null,
      garnish: "grenadine",
      level: 0,
    });
  });
});
