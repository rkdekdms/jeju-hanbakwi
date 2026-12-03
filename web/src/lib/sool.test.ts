import { describe, expect, it } from "vitest";
import {
  breweriesOf,
  numberParts,
  sameBreweryOthers,
  searchSools,
  telHref,
  wrapAfterUnderscore,
  cityOf,
  filterByBrewery,
  filterByGroup,
  formatSpec,
  groupOf,
  MAX_FOOD_LENGTH,
  normalizeFood,
  nextShelfCount,
  SHELF_STEP,
  GRID_STEP,
  completeAnswers,
  pickNote,
  shortBreweryName,
  type Sool,
} from "./sool";

// 테스트 안에 직접 적은 술. 진짜 데이터 40건은 서버(DB)에 있고, 그 검사는 api/tests/test_sool_data.py 가 맡습니다.
function sool(id: string, kind: string, address = "제주 제주시", extra: Partial<Sool> = {}): Sool {
  return {
    id, name: id, kind, abv: null, volume_ml: null, intro: "", feature: "", brewery: "양조장", address, homepage: "", awards: [],
    lat: null, lng: null, location_precision: "", image_url: null, image_source_url: null, ...extra,
  };
}

const SAMPLE: Sool[] = [
  sool("a", "탁주(고도)"),
  sool("b", "탁주(저도)"),
  sool("c", "약주"),
  sool("d", "증류주", "제주특별자치도 서귀포시"),
  sool("e", "과실주"),
  sool("f", "리큐르"),
];

describe("groupOf", () => {
  it("원본 주종을 큰 갈래로 묶는다", () => {
    expect(groupOf("탁주(고도)")).toBe("탁주");
    expect(groupOf("탁주(저도)")).toBe("탁주");
    expect(groupOf("증류주")).toBe("증류주");
  });

  it("모르는 주종은 null", () => {
    expect(groupOf("맥주")).toBeNull();
  });
});

describe("filterByGroup", () => {
  it("고르지 않으면 전부", () => {
    expect(filterByGroup(SAMPLE, null)).toHaveLength(SAMPLE.length);
  });

  it("탁주를 고르면 고도 · 저도가 함께 남는다", () => {
    expect(filterByGroup(SAMPLE, "탁주").map((s) => s.id)).toEqual(["a", "b"]);
  });

  it("맞는 술이 없으면 빈 목록", () => {
    expect(filterByGroup([], "약주")).toEqual([]);
  });
});

describe("formatSpec", () => {
  it("도수와 용량을 잇는다", () => {
    expect(formatSpec(40, 500)).toBe("40도 · 500ml");
  });

  it("없는 값은 뺀다", () => {
    expect(formatSpec(40, null)).toBe("40도");
    expect(formatSpec(null, null)).toBe("");
  });
  it("도수 표기를 언어에 맞게 바꿀 수 있다", () => {
    expect(formatSpec(40, 500, (n) => `${n}% ABV`)).toBe("40% ABV · 500ml");
  });
});

describe("cityOf", () => {
  it("주소 쓰는 법이 달라도 시를 찾는다", () => {
    expect(cityOf("제주특별자치도 서귀포시 남원읍 신례천로46")).toBe("서귀포시");
    expect(cityOf("제주 제주시 구좌읍 종달로5길 27")).toBe("제주시");
    expect(cityOf("제주도 어딘가")).toBe("");
  });
});

describe("shortBreweryName", () => {
  it("회사 형태를 뗀다", () => {
    expect(shortBreweryName("농업회사법인 주식회사 시트러스")).toBe("시트러스");
    expect(shortBreweryName("㈜시트러스")).toBe("시트러스");
    expect(shortBreweryName("농업회사법인 (주)덕두도가")).toBe("덕두도가");
  });

  it("다 떼면 빈 글이 되는 이름은 그대로", () => {
    expect(shortBreweryName("주식회사")).toBe("주식회사");
  });
});

describe("breweriesOf", () => {
  const a = sool("a", "약주", "", { brewery: "㈜시트러스", lat: 33.3, lng: 126.6 });
  const b = sool("b", "과실주", "", { brewery: "시트러스", lat: 33.3, lng: 126.6 });
  const c = sool("c", "증류주", "", { brewery: "토향", lat: 33.4, lng: 126.2 });
  const noPlace = sool("d", "약주");

  it("같은 좌표의 술을 한 핀으로 묶고, 가장 짧은 이름을 쓴다", () => {
    const pins = breweriesOf([a, b, c]);
    expect(pins).toHaveLength(2);
    expect(pins[0].name).toBe("시트러스");
    expect(pins[0].sools.map((s) => s.id)).toEqual(["a", "b"]);
  });

  it("좌표가 없는 술은 뺀다", () => {
    expect(breweriesOf([noPlace])).toEqual([]);
  });

  it("핀 전화번호는 묶인 술 중 처음으로 번호가 있는 것을 쓰고, 없으면 빈 글", () => {
    const withPhone = { ...a, id: "e", phone: "064-767-9800" };
    expect(breweriesOf([b, withPhone])[0].phone).toBe("064-767-9800");
    expect(breweriesOf([c])[0].phone).toBe("");
  });

  it("telHref: 줄표를 빼고 숫자만 남긴다", () => {
    expect(telHref("064-767-9800")).toBe("tel:0647679800");
  });

  it("핀으로 거르면 그 양조장 술만 남는다", () => {
    const [citrus] = breweriesOf([a, b, c]);
    expect(filterByBrewery([a, b, c], citrus).map((s) => s.id)).toEqual(["a", "b"]);
    expect(filterByBrewery([a, b, c], null)).toHaveLength(3);
  });
});

describe("normalizeFood", () => {
  it("앞뒤 빈칸을 지우고 가운데 빈칸은 하나로 줄입니다", () => {
    expect(normalizeFood("  광어   회 ")).toBe("광어 회");
  });
  it("빈칸만 있으면 빈 값이라 찾지 않습니다", () => {
    expect(normalizeFood("   ")).toBe("");
  });
  it("서버가 받는 30자까지만 남깁니다", () => {
    expect(normalizeFood("가".repeat(40))).toHaveLength(MAX_FOOD_LENGTH);
  });
});

describe("pickNote", () => {
  const sool = {} as Sool;
  it("AI 가 고른 술은 'AI 추천'을 앞에 붙입니다", () => {
    expect(pickNote({ sool, score: 3, by: "ai", reason: "감귤 향이 산뜻해요" })).toBe("AI 추천 · 감귤 향이 산뜻해요");
  });
  it("규칙으로 고른 술은 이유만 보여 줍니다", () => {
    expect(pickNote({ sool, score: 2, by: "rule", reason: "직접 언급: 삼겹살" })).toBe("직접 언급: 삼겹살");
  });
});

describe("completeAnswers", () => {
  it("세 질문을 다 골라야 답이 완성됩니다", () => {
    expect(completeAnswers({ strength: "light", taste: "sweet" })).toBeNull();
    expect(completeAnswers({ strength: "light", taste: "sweet", scent: "any" })).toEqual({
      strength: "light",
      taste: "sweet",
      scent: "any",
    });
  });
});

describe("nextShelfCount", () => {
  it("한 번에 9개씩 늘립니다", () => {
    expect(SHELF_STEP).toBe(9);
    expect(nextShelfCount(9, 40)).toBe(18);
  });
  it("넓은 화면은 12개씩 늘립니다(2 · 3 · 4열 모두 줄이 맞음)", () => {
    expect(GRID_STEP % 12).toBe(0);
    expect(nextShelfCount(GRID_STEP, 40, GRID_STEP)).toBe(24);
  });
  it("전체 수를 넘지 않습니다", () => {
    expect(nextShelfCount(36, 40)).toBe(40);
    expect(nextShelfCount(3, 3)).toBe(3);
  });
});

describe("numberParts", () => {
  it("숫자와 낱말을 나눕니다(한국어 · 영어 순서 그대로)", () => {
    expect(numberParts("양조장 16곳")).toEqual([
      { text: "양조장 ", isNumber: false },
      { text: "16", isNumber: true },
      { text: "곳", isNumber: false },
    ]);
    expect(numberParts("40 liquors")).toEqual([
      { text: "40", isNumber: true },
      { text: " liquors", isNumber: false },
    ]);
  });
});

describe("wrapAfterUnderscore", () => {
  it("_ 뒤에서 나누고, 이어 붙이면 원래 이름", () => {
    const name = "한국농수산식품유통공사_전통주정보";
    expect(wrapAfterUnderscore(name)).toEqual(["한국농수산식품유통공사_", "전통주정보"]);
    expect(wrapAfterUnderscore(name).join("")).toBe(name);
    expect(wrapAfterUnderscore("전통주정보")).toEqual(["전통주정보"]);
  });
});

describe("searchSools", () => {
  const list = [
    sool("a", "탁주", undefined, { name: "감귤 막걸리", brewery: "제주샘주" }),
    sool("b", "증류주", undefined, { name: "고소리술", brewery: "제주고소리술익는집" }),
    sool("c", "약주", undefined, { name: "Omegi", brewery: "Seongeup" }),
  ];
  it("술 이름 · 양조장 이름으로 찾고, 띄어쓰기 · 대소문자는 무시합니다", () => {
    expect(searchSools(list, "막걸리").map((s) => s.id)).toEqual(["a"]);
    expect(searchSools(list, "제주 샘주").map((s) => s.id)).toEqual(["a"]);
    expect(searchSools(list, "고소리").map((s) => s.id)).toEqual(["b"]);
    expect(searchSools(list, "omegi").map((s) => s.id)).toEqual(["c"]);
  });
  it("검색어가 비면 전부, 맞는 것이 없으면 빈 목록", () => {
    expect(searchSools(list, "  ")).toHaveLength(3);
    expect(searchSools(list, "없는술")).toEqual([]);
  });
});

describe("sameBreweryOthers", () => {
  it("같은 양조장의 다른 술만, 자기 자신은 빼고", () => {
    const list = [
      sool("a", "탁주", undefined, { brewery: "제주샘주" }),
      sool("b", "약주", undefined, { brewery: "제주샘주" }),
      sool("c", "증류주", undefined, { brewery: "다른곳" }),
    ];
    expect(sameBreweryOthers(list, list[0]).map((s) => s.id)).toEqual(["b"]);
    expect(sameBreweryOthers(list, list[2])).toEqual([]);
  });
});
