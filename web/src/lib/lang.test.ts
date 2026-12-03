import { describe, expect, it } from "vitest";
import { LANG_OPTIONS, TAMRA, TAMRA_EN } from "./brand";
import { cityLabel, groupLabel, kindLabel, LANGS, pairingNoteFor, parseLang, tasteNoteFor, textFor } from "./lang";
import { SOOL_GROUPS, type Sool } from "./sool";

const sool = { id: "a", name: "A" } as Sool;

describe("TAMRA_EN", () => {
  it("한국어 문구와 칸 이름이 똑같다(빠진 번역 · 남는 칸이 없게)", () => {
    expect(Object.keys(TAMRA_EN).sort()).toEqual(Object.keys(TAMRA).sort());
  });

  it("함수 칸은 영어에서도 함수이고, 같은 수의 값을 받는다", () => {
    for (const [key, value] of Object.entries(TAMRA)) {
      const en = TAMRA_EN[key as keyof typeof TAMRA];
      expect(typeof en, key).toBe(typeof value);
      if (typeof value === "function") expect((en as typeof value).length, key).toBe(value.length);
    }
  });

  it("취향 질문 · 예시 음식은 서버에 보내는 값이 한국어판과 같다(보이는 글만 다름)", () => {
    const values = (t: typeof TAMRA) => t.tasteQuestions.map((q) => [q.key, q.options.map((o) => o.value)]);
    expect(values(TAMRA_EN)).toEqual(values(TAMRA));
    expect(TAMRA_EN.pairingExamples.map((f) => f.value)).toEqual(TAMRA.pairingExamples.map((f) => f.value));
    expect(TAMRA_EN.pairingExamples.map((f) => f.label)).not.toEqual(TAMRA.pairingExamples.map((f) => f.label));
  });

  it("언어 고르기 버튼은 두 언어를 모두 담는다", () => {
    expect(LANG_OPTIONS.map((o) => o.value)).toEqual([...LANGS]);
  });
});

describe("parseLang · textFor", () => {
  it("저장된 en 만 영어, 그 밖(빈 값 · 망가진 값)은 한국어", () => {
    expect(parseLang("en")).toBe("en");
    expect(parseLang("ko")).toBe("ko");
    expect(parseLang(null)).toBe("ko");
    expect(parseLang(undefined)).toBe("ko");
    expect(parseLang("fr")).toBe("ko");
  });

  it("언어에 맞는 문구 묶음을 고른다", () => {
    expect(textFor("ko")).toBe(TAMRA);
    expect(textFor("en")).toBe(TAMRA_EN);
  });
});

describe("갈래 · 도시 · 주종 이름", () => {
  it("모든 갈래에 두 언어 이름이 있고, 한국어 칩은 익숙한 이름", () => {
    for (const g of SOOL_GROUPS) {
      expect(groupLabel(g, "ko")).toBeTruthy();
      expect(groupLabel(g, "en")).toMatch(/^[A-Za-z]/);
    }
    expect(groupLabel("증류주", "en")).toBe("Spirits");
    expect(groupLabel("탁주", "ko")).toBe("막걸리");
    expect(groupLabel("증류주", "ko")).toBe("소주·증류주");
  });

  it("주소에서 도시를 찾아 언어에 맞게 보여 준다", () => {
    expect(cityLabel("제주특별자치도 제주시 애월읍", "ko")).toBe("제주시");
    expect(cityLabel("제주특별자치도 제주시 애월읍", "en")).toBe("Jeju City");
    expect(cityLabel("제주 서귀포시 표선면", "en")).toBe("Seogwipo City");
    expect(cityLabel("주소 없음", "en")).toBe("");
  });

  it("주종은 한국어면 원본 그대로, 영어면 갈래 이름(모르는 주종은 원본)", () => {
    expect(kindLabel("탁주(고도)", "ko")).toBe("탁주(고도)");
    expect(kindLabel("탁주(고도)", "en")).toBe(TAMRA_EN.groupNames["탁주"]);
    expect(kindLabel("기타주류", "en")).toBe("기타주류");
  });
});

describe("추천 이유 글", () => {
  it("음식 추천: 한국어는 서버 이유, 영어는 누가 · 어떻게 골랐는지", () => {
    const ai = { sool, score: 3, by: "ai" as const, reason: "기름진 맛을 잡아 줌" };
    const named = { sool, score: 2, by: "rule" as const, reason: "직접 언급: 삼겹살" };
    const family = { sool, score: 1, by: "rule" as const, reason: "돼지고기: 수육" };
    expect(pairingNoteFor(ai, "ko")).toBe("AI 추천 · 기름진 맛을 잡아 줌");
    expect(pairingNoteFor(named, "ko")).toBe("직접 언급: 삼겹살");
    expect(pairingNoteFor(ai, "en")).toBe("AI pick");
    expect(pairingNoteFor(named, "en")).toBe("Named in description");
    expect(pairingNoteFor(family, "en")).toBe("Similar dish in description");
  });

  it("취향 추천: 한국어는 이유를 이어 붙이고, 영어는 한 줄로 바꾼다", () => {
    const pick = { sool, score: 5, reasons: ["도수 맞음", "감귤"] };
    expect(tasteNoteFor(pick, "ko")).toBe("도수 맞음 · 감귤");
    expect(tasteNoteFor(pick, "en")).toBe(TAMRA_EN.tasteMatch);
  });
});
