"""환경변수(.env)를 한 곳에서 읽습니다.

비밀 값은 코드에 적지 않고 api/.env 파일에 둡니다. (.env 는 git 에 올라가지 않습니다)
처음에는 .env.example 을 .env 로 복사해서 값을 채우세요.
"""

import os
from pathlib import Path

from dotenv import load_dotenv

# 어디서 실행하든 api/.env 를 읽도록 이 파일 위치를 기준으로 찾습니다.
load_dotenv(Path(__file__).parent / ".env")


def _env(name: str, default: str = "") -> str:
    return os.getenv(name, default).strip()


class Settings:
    # Supabase (DB)
    supabase_url = _env("SUPABASE_URL").rstrip("/")
    supabase_service_role_key = _env("SUPABASE_SERVICE_ROLE_KEY")

    # AI(Gemini). 키가 비어 있으면 AI 를 부르지 않고 규칙으로만 동작합니다.
    gemini_api_key = _env("GEMINI_API_KEY")
    # 빠른 모델이 기본입니다. 12초 안에 답해야 해서 느린 모델(flash · latest)은 시간 초과가 잦았습니다(2026-12-01 확인).
    gemini_model = _env("GEMINI_MODEL") or "gemini-3.5-flash-lite"
    # 관리자 AI 명령은 DB 를 바꾸는 일이라 정확해야 합니다. 가벼운 모델은 칸을 빼먹거나 엉뚱한 글을 써서, 느려도 나은 모델을 씁니다(약 10초).
    admin_ai_model = _env("ADMIN_AI_MODEL") or "gemini-3.5-flash"

    # 관리자 모드(/admin/…) 비밀번호. 비어 있으면 관리자 주소는 모두 503(아무도 못 씀).
    admin_password = _env("ADMIN_PASSWORD")

    # 이 서버를 불러도 되는 화면 주소들(쉼표로 구분). 배포한 웹·앱 주소를 여기에 추가합니다.
    allowed_origins = [o.strip() for o in _env("ALLOWED_ORIGINS", "http://localhost:3000").split(",") if o.strip()]


settings = Settings()
