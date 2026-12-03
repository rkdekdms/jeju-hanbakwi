-- 005_sool_phone.sql — 내 과제(탐라아라길): 술에 양조장 문의 전화 칸 더하기
-- 004 다음에 실행합니다. (여러 번 실행해도 안전)
-- 왜: 지도에서 양조장에 바로 전화를 걸 수 있게 합니다. 값은 seed_sools.sql 이 채웁니다.

alter table public.sools add column if not exists phone text not null default '';  -- 예: 064-767-9800
