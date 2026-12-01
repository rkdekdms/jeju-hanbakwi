import { describe, expect, it } from "vitest";
import {
  SOOL_GROUPS,
  breweriesOf,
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
  photoOf,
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
});

describe("cityOf", () => {
  it("주소 쓰는 법이 달라도 시를 찾는다", () => {
    expect(cityOf("제주특별자치도 서귀포시 남원읍 신례천로46")).toBe("서귀포시");
    expect(cityOf("제주 제주시 구좌읍 종달로5길 27")).toBe("제주시");
    expect(cityOf("제주도 어딘가")).toBe("");
  });
});

describe("photoOf", () => {
  it("갈래마다 사진과 출처가 있다", () => {
    for (const g of SOOL_GROUPS) {
      const p = photoOf(SAMPLE.find((s) => groupOf(s.kind) === g)!);
      expect(p.src).toMatch(/^\/images\/sool\//);
      expect(p.page).toMatch(/^https:\/\/commons\.wikimedia\.org\//);
    }
  });

  it("모르는 주종이면 약주(항아리) 사진", () => {
    expect(photoOf(sool("x", "맥주")).src).toBe("/images/sool/yakju.jpg");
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
  it("넓은 화면은 6개씩 늘립니다", () => {
    expect(nextShelfCount(GRID_STEP, 40, GRID_STEP)).toBe(12);
  });
  it("전체 수를 넘지 않습니다", () => {
    expect(nextShelfCount(36, 40)).toBe(40);
    expect(nextShelfCount(3, 3)).toBe(3);
  });
});
