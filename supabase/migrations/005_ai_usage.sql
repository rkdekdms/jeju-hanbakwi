-- 005_ai_usage.sql — 내 과제(탐라아라길): AI 음식 추천 사용 횟수
-- 004 다음에 실행합니다. (여러 번 실행해도 안전)
-- 왜: 서버의 AI 키(GEMINI_API_KEY)를 아무나 끝없이 쓰지 못하게, 기기마다 무료 3번 · 같은 IP 하루 30번까지만 셉니다.
-- 이 표가 없어도 서버는 돌아갑니다(그때는 서버 메모리에서 셈 — 서버가 다시 켜지면 0 부터).

create table if not exists public.ai_usage (
  subject    text primary key,                 -- "device:<기기 번호>" 또는 "ip:<IP 해시>:<날짜>" (IP 는 그대로 두지 않음)
  used       integer not null default 0,       -- 서버 키로 AI 추천을 받은 횟수
  updated_at timestamptz not null default now()
);

-- 화면(anon 키)에서는 읽고 쓰지 못하게 막습니다. 서버는 비밀 키로 접속해 RLS 를 건너뜁니다.
alter table public.ai_usage enable row level security;
