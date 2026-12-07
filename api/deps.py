"""주소(라우터)들이 함께 쓰는 "주입할 것"들. (의존성 주입)

FastAPI 의 Depends(...) 에 넣는 함수입니다. 주소는 "무엇이 필요한지"만 적고,
실제로 무엇을 줄지는 여기서 정합니다. 그래서 테스트에서는 가짜로 바꿔 끼울 수 있습니다.

  DB  → repo.get_repo
  관리자 → require_admin (X-Admin-Password 헤더 확인, services/admin_auth.py)

앞으로 주소들이 함께 쓸 것이 생기면 여기에 함수를 더합니다.
"""

from fastapi import Header, HTTPException, Request

from config import settings
from services.admin_auth import AdminDisabled, TooManyFailures, WrongPassword, check_password
from services.ai_quota import client_ip


def require_admin(request: Request, x_admin_password: str | None = Header(default=None)) -> None:
    """관리자 비밀번호가 맞을 때만 주소로 들어가게 합니다. 틀리면 401, 너무 많이 틀리면 429, 꺼져 있으면 503."""
    ip = client_ip(request.headers, request.client.host if request.client else "")
    try:
        check_password(x_admin_password, settings.admin_password, ip)
    except AdminDisabled:
        raise HTTPException(status_code=503, detail="관리자 모드가 꺼져 있어요. 서버에 ADMIN_PASSWORD 를 넣어 주세요.")
    except TooManyFailures:
        raise HTTPException(status_code=429, detail="비밀번호를 너무 많이 틀렸어요. 1분 뒤에 다시 해 주세요.")
    except WrongPassword:
        raise HTTPException(status_code=401, detail="관리자 비밀번호가 맞지 않아요.")
