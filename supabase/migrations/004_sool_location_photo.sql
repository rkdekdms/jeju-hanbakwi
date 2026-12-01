-- 004_sool_location_photo.sql — 내 과제(탐라아라길): 술에 양조장 좌표와 상품 사진 칸 더하기
-- 003 다음에 실행합니다. (여러 번 실행해도 안전)

alter table public.sools add column if not exists lat                double precision;  -- 양조장 위도
alter table public.sools add column if not exists lng                double precision;  -- 양조장 경도
alter table public.sools add column if not exists location_precision text not null default '';  -- 건물 · 도로 · 동네
alter table public.sools add column if not exists image_url          text;              -- 웹의 상품 사진 경로
alter table public.sools add column if not exists image_source_url   text;              -- 사진 출처(더술닷컴 상품 쪽)
