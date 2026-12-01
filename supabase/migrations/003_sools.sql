-- 003_sools.sql — 내 과제(탐라아라길): 제주의 술 테이블
-- 001 · 002 다음에 실행합니다. (여러 번 실행해도 안전)
-- 데이터는 supabase/seed_sools.sql 로 넣습니다.

create table if not exists public.sools (
  id          text primary key,                       -- 주소에 쓰는 영문 이름 (예: gwigam)
  name        text not null,
  kind        text not null,                          -- 원본 주종 그대로: 탁주(고도) · 약주 · 증류주 …
  abv         numeric,                                -- 알코올 도수(%). 원본에 없으면 null
  volume_ml   integer,                                -- 용량(ml). 원본에 없으면 null
  intro       text not null default '',               -- 제품 소개 (원본 그대로)
  feature     text not null default '',               -- 특징 · 어울리는 음식 (원본 그대로)
  brewery     text not null,
  address     text not null default '',
  homepage    text not null default '',
  awards      text[] not null default '{}',
  sort_order  integer not null default 0,             -- 화면에 보여 줄 순서
  updated_at  timestamptz not null default now()
);

-- spots 와 같은 보안: 웹·앱의 공개 키로는 못 읽고, 비밀 키를 가진 서버만 읽습니다.
alter table public.sools enable row level security;
revoke all on public.sools from anon, authenticated;
grant  all on public.sools to service_role;
