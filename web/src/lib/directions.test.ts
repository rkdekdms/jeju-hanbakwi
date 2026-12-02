import { describe, expect, it } from "vitest";
import { kakaoDirectionsUrl, naverDirectionsUrl } from "./directions";

const place = { name: "제주 양조장", lat: 33.5123, lng: 126.5321 };

describe("길찾기 주소", () => {
  it("네이버: 경도는 ex, 위도는 ey, 이름은 ename(한글 인코딩)", () => {
    const url = new URL(naverDirectionsUrl(place));
    expect(url.origin + url.pathname).toBe("https://m.map.naver.com/route.nhn");
    expect(url.searchParams.get("ex")).toBe("126.5321");
    expect(url.searchParams.get("ey")).toBe("33.5123");
    expect(url.searchParams.get("ename")).toBe("제주 양조장");
    expect(url.searchParams.get("menu")).toBe("route");
  });

  it("카카오: /link/to/이름,위도,경도", () => {
    expect(kakaoDirectionsUrl(place)).toBe(
      `https://map.kakao.com/link/to/${encodeURIComponent("제주 양조장")},33.5123,126.5321`,
    );
  });

  it("카카오: 이름에 쉼표가 있어도 위도 · 경도 칸이 섞이지 않는다", () => {
    const url = kakaoDirectionsUrl({ ...place, name: "A, B" });
    expect(url).toBe("https://map.kakao.com/link/to/A%2C%20B,33.5123,126.5321");
    expect(url.split("/link/to/")[1].split(",")).toHaveLength(3);
  });
});
