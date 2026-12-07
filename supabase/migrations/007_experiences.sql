-- 007_experiences.sql — 내 과제(탐라아라길): 경험하기 체험(술 빚기 · 증류 체험을 하는 곳)을 DB 로
-- 006 다음에 실행합니다. (여러 번 실행해도 안전: 표가 있으면 두고, 같은 slug 는 다시 넣지 않음)
-- Supabase 대시보드 > SQL Editor 에 붙여 넣고 Run 을 누릅니다.
-- 처음 넣는 4곳은 api/data/experiences.json(공식 안내를 옮긴 것)과 같습니다. 그 뒤로는 관리자 화면에서 고칩니다.

create table if not exists public.experience_places (
  slug        text primary key,                       -- 자세히 보기 주소(/visit/slug). 영문 소문자 · 숫자 · -
  name        text not null,                          -- 운영하는 곳
  area        text not null default '',               -- 지역(시 · 읍면)
  kinds       text[] not null default '{}',          -- 카드 앞면 꼬리표(무슨 체험인지 짧게)
  intro       text not null default '',
  address     text not null default '',
  contact     text not null default '',               -- 대표 문의 전화. 체험마다 다르면 '' (프로그램 쪽에 적음)
  booking     text not null default '',               -- 예약 조건 · 인원 · 휴무
  homepage    text not null default '',
  instagram   text not null default '',
  source      text not null default '',               -- 프로그램 · 요금을 옮긴 원문 주소
  checked     text not null default '',               -- 원문을 확인한 날(YYYY-MM-DD)
  photo       jsonb,                                  -- 사진과 출처. 없으면 null(화면은 사진 없이 그림)
  programs    jsonb not null default '[]',            -- 체험 프로그램 목록: [{title, what, duration, price, booking, contact}]
  amenities   jsonb,                                  -- 편의 정보. 원문에 없으면 null
  sort_order  integer not null default 0,             -- 화면에 보여 줄 순서
  hidden      boolean not null default false,         -- 지우기 대신 숨기기(관리자 화면에서 되살림)
  updated_at  timestamptz not null default now()
);

-- sools 와 같은 보안: 웹·앱의 공개 키로는 못 읽고, 비밀 키를 가진 서버만 읽고 씁니다.
alter table public.experience_places enable row level security;
revoke all on public.experience_places from anon, authenticated;
grant  all on public.experience_places to service_role;

insert into public.experience_places
  (slug, name, area, kinds, intro, address, contact, booking, homepage, instagram, source, checked, photo, programs, amenities, sort_order)
values
  ($q$seongeup$q$, $q$성읍민속마을 체험공방$q$, $q$서귀포시 표선면$q$, array[$q$오메기술 빚기$q$, $q$고소리술 빚기$q$, $q$누룩 만들기$q$]::text[], $q$제주 민속마을 안 체험공방에서 제주 전통술을 빚습니다.$q$, $q$$q$, $q$$q$, $q$사전 예약$q$, $q$$q$, $q$$q$, $q$https://www.jeju.go.kr/seongeup/program/info.htm$q$, $q$2026-12-03$q$, $q${"kind": "place", "src": "/images/visit/seongeup.jpg", "alt": "남쪽 성문 위에서 내려다본 성읍민속마을의 초가지붕들", "credit": "Trainholic", "license": "CC BY-SA 4.0", "page": "https://commons.wikimedia.org/wiki/File:Seongeup_Historic_Village.jpg"}$q$::jsonb, $q$[{"title": "오메기술 빚기", "what": "제주 좁쌀 술인 오메기술을 빚고 맛보며, 전통 누룩도 만들어 봅니다.", "duration": "1~2시간", "price": "30,000~50,000원", "booking": "연중무휴 · 사전예약 필수", "contact": "010-6640-1559"}, {"title": "고소리술 빚기", "what": "제주 증류주 고소리술을 빚고 맛보며, 전통 누룩과 손막걸리도 만들어 봅니다.", "duration": "4시간", "price": "25,000원 이내", "booking": "사전예약제", "contact": "010-8664-3276"}]$q$::jsonb, null, 1),
  ($q$gosori$q$, $q$제주고소리술익는집$q$, $q$서귀포시 표선면$q$, array[$q$누룩 만들기$q$, $q$쉰다리 빚기$q$]::text[], $q$식품명인 제84호 · 제주 무형문화재 제11호 김희숙 명인과 전수자들이 제주 술을 옛 방식으로 빚는 곳입니다.$q$, $q$서귀포시 표선면 중산간동로 4726$q$, $q$064-787-5046$q$, $q$2~50명 · 휴무는 그때그때 달라 미리 문의$q$, $q$https://www.jejugosorisul.com/index.php$q$, $q$https://www.instagram.com/jeju_island_brewery/$q$, $q$https://thesooltourism.com/brewery/list/detail.do?seq=B0000141$q$, $q$2026-12-03$q$, $q${"kind": "official", "src": "/images/official/gosori-place.png", "alt": "제주고소리술익는집 마당의 고소리(소줏고리) 모양 간판과 돌담 너머 건물", "credit": "찾아가는 양조장", "license": "공식 사진(학습용)", "page": "https://thesooltourism.com/brewery/list/detail.do?seq=B0000141"}$q$::jsonb, $q$[{"title": "누룩 만들기 & 쉰다리 빚기", "what": "전통 방식으로 누룩 빚는 법을 식품명인에게 배웁니다.", "duration": "1시간 20분", "price": "40,000원", "booking": "", "contact": ""}]$q$::jsonb, $q${"facilities": ["화장실", "와이파이", "카페", "에어컨", "금연"], "kids": "입장 가능", "sameDay": "불가능", "accessible": "별도 시설 없음", "language": "지원 불가"}$q$::jsonb, 2),
  ($q$gottbatt$q$, $q$제주곶밭$q$, $q$서귀포시 중문(상예동)$q$, array[$q$진 증류$q$, $q$감귤 막걸리 빚기$q$]::text[], $q$감귤밭 옆 양조장에서 제주 재료로 술을 내리고 빚습니다.$q$, $q$서귀포시 일주서로 1262$q$, $q$064-739-1254$q$, $q$홈페이지 예약(당일 예약은 전화) · 화 · 수 휴무$q$, $q$https://www.jejugottbatt.com$q$, $q$$q$, $q$https://www.jejugottbatt.com/classinfo$q$, $q$2026-12-03$q$, $q${"kind": "official", "src": "/images/official/gottbatt-place.jpg", "alt": "아치 창이 줄지어 난 붉은 벽돌 2층 건물, 제주곶밭 양조장", "credit": "제주곶밭 공식 홈페이지", "license": "공식 사진(학습용)", "page": "https://www.jejugottbatt.com/space"}$q$::jsonb, $q$[{"title": "진(GIN) 증류 클래스", "what": "제주 재료로 진을 직접 증류하고, 만든 진(375ml) 2병을 가져갑니다.", "duration": "2시간 내외", "price": "99,000원", "booking": "상시", "contact": ""}, {"title": "감귤 막걸리 빚기", "what": "감귤 막걸리를 빚습니다. 천혜향 막걸리도 있습니다.", "duration": "1시간 내외", "price": "감귤 50,000원 · 천혜향 60,000원", "booking": "감귤 철(겨울~봄)에만", "contact": ""}]$q$::jsonb, null, 3),
  ($q$saemju$q$, $q$제주샘주$q$, $q$제주시 애월읍$q$, array[$q$쉰다리 만들기$q$, $q$오메기떡 만들기$q$, $q$고소리술 칵테일$q$]::text[], $q$고소리술 · 오메기술을 화산 암반수와 제주 농산물로 빚는 양조장입니다.$q$, $q$제주시 애월읍 애원로 283$q$, $q$064-799-4225$q$, $q$10~50명 · 체험은 평일 10~16시 · 휴무는 그때그때 달라 미리 문의$q$, $q$https://www.jejusaemju.co.kr$q$, $q$https://www.instagram.com/jejusaemju/$q$, $q$https://thesooltourism.com/brewery/list/detail.do?seq=B0000144$q$, $q$2026-12-03$q$, $q${"kind": "official", "src": "/images/official/saemju-place.png", "alt": "돌담 옆에 선 \"제주샘酒 찾아가는 양조장\" 나무 간판과 작은 건물", "credit": "찾아가는 양조장", "license": "공식 사진(학습용)", "page": "https://thesooltourism.com/brewery/list/detail.do?seq=B0000144"}$q$::jsonb, $q$[{"title": "쉰다리 만들기", "what": "쉰 밥을 헹궈 누룩과 섞어 발효시키던 제주의 여름 음료 쉰다리를 만듭니다.", "duration": "40분", "price": "20,000원", "booking": "", "contact": ""}, {"title": "오메기떡 만들기", "what": "오메기술의 바탕이 되는 오메기떡을 직접 빚습니다.", "duration": "40분", "price": "20,000원", "booking": "", "contact": ""}, {"title": "칵테일 만들기", "what": "제주샘주의 고소리술로 양조장 레시피를 따라 칵테일을 만들고 맛봅니다. (성인만)", "duration": "1시간", "price": "30,000원", "booking": "", "contact": ""}]$q$::jsonb, $q${"facilities": ["주차장", "화장실", "흡연구역", "와이파이", "에어컨"], "kids": "입장 가능", "sameDay": "불가능", "accessible": "휠체어 출입구", "language": "지원 불가(통역사와 함께 오면 가능)"}$q$::jsonb, 4)
on conflict (slug) do nothing;
