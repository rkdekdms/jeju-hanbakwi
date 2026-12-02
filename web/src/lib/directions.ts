// 양조장까지 길찾기 주소(네이버 지도 · 카카오맵). 화면 없이 시험하려고 순수 함수로 둡니다.
// 출발지는 비워 둡니다 — 지도 앱/사이트가 지금 내 위치를 출발지로 잡아 줍니다.
// 좌표는 양조장 주소를 OpenStreetMap 으로 바꾼 "대략 위치"라서, 도착지 이름도 함께 넘겨 지도에서 알아보기 쉽게 합니다.
// 앱(app/lib/directions.dart)도 같은 주소를 씁니다.

export type Place = { name: string; lat: number; lng: number };

/** 네이버 지도 길찾기(자동차). 휴대폰에서는 네이버 지도 앱이나 모바일 길찾기로 이어집니다. */
export function naverDirectionsUrl({ name, lat, lng }: Place): string {
  const q = new URLSearchParams({
    menu: "route",
    ename: name,
    ex: String(lng), // 네이버는 x = 경도, y = 위도
    ey: String(lat),
    pathType: "0",
    showMap: "true",
  });
  return `https://m.map.naver.com/route.nhn?${q.toString()}`;
}

/** 카카오맵 길찾기. 주소 모양: /link/to/이름,위도,경도 — 이름 안의 쉼표는 %2C 로 바꿔 칸이 섞이지 않게 합니다. */
export function kakaoDirectionsUrl({ name, lat, lng }: Place): string {
  return `https://map.kakao.com/link/to/${encodeURIComponent(name)},${lat},${lng}`;
}
