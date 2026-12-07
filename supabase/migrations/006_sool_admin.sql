-- 006_sool_admin.sql — 내 과제(탐라아라길): 관리자 모드(술 고치기 · 숨기기)
-- 005 다음에 실행합니다. (여러 번 실행해도 안전)
-- Supabase 대시보드 > SQL Editor 에 붙여 넣고 Run 을 누릅니다.

-- 지우기 대신 숨기기: 실수로 지워도 관리자 화면에서 되살릴 수 있게 합니다. 숨긴 술은 지도 · 추천에 나오지 않습니다.
alter table public.sools add column if not exists hidden boolean not null default false;

-- 문의 전화를 관리자가 고칠 수 있게 DB 칸을 둡니다. 비어 있으면 서버가 api/data/sool_phones.json 의 번호를 씁니다.
alter table public.sools add column if not exists phone text not null default '';
