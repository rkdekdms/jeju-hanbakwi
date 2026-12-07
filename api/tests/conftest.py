import sys
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

# api 폴더를 import 경로에 넣어 `import main` 이 되게 합니다.
sys.path.insert(0, str(Path(__file__).parent.parent))

import main  # noqa: E402
from config import settings  # noqa: E402
from repo import get_repo  # noqa: E402
from tests.fakes import FakeRepo  # noqa: E402


@pytest.fixture(autouse=True)
def no_real_keys(monkeypatch):
    """테스트는 진짜 Supabase · AI 를 부르지 않습니다. (PC 에 키가 있어도 비웁니다)"""
    monkeypatch.setattr(settings, "supabase_url", "")
    monkeypatch.setattr(settings, "supabase_service_role_key", "")
    monkeypatch.setattr(settings, "gemini_api_key", "")


@pytest.fixture(autouse=True)
def fresh_ai_quota():
    """AI 사용 횟수 · 1분 호출 수는 서버 메모리에도 남으므로, 테스트마다 비웁니다."""
    from services import ai_quota

    from services import admin_auth

    ai_quota._memory_usage.clear()
    ai_quota._recent_calls.clear()
    admin_auth._failures.clear()  # 관리자 비밀번호 틀린 횟수도


@pytest.fixture
def repo():
    return FakeRepo()


@pytest.fixture
def client(repo):
    main.app.dependency_overrides[get_repo] = lambda: repo
    yield TestClient(main.app)
    main.app.dependency_overrides.clear()
