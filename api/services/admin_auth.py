"""관리자 비밀번호 확인. (모든 /admin/… 주소)

왜 로그인 대신 비밀번호 하나: 이 과제에는 회원 기능이 없고, 관리자는 한 사람(나)뿐입니다.
비밀번호는 api/.env 의 ADMIN_PASSWORD 에만 두고, 화면은 X-Admin-Password 헤더로 보냅니다(주소에 남지 않게).

지키는 것
- 비밀번호가 설정되지 않았으면 아무도 못 씁니다(AdminDisabled → 503). 빈 비밀번호로 열리는 일이 없게.
- 비교는 secrets.compare_digest 로(글자를 하나씩 맞혀 보는 시간 차 공격을 막음).
- 같은 IP 가 1분에 FAIL_LIMIT 번 넘게 틀리면 잠깐 막습니다(TooManyFailures → 429). 서버 메모리로 셉니다.
"""

import hashlib
import secrets
import time
from collections import deque

FAIL_LIMIT = 5
FAIL_SECONDS = 60

_failures: dict[str, deque] = {}


class AdminDisabled(Exception):
    """ADMIN_PASSWORD 가 비어 있음"""


class WrongPassword(Exception):
    """비밀번호가 없거나 틀림"""


class TooManyFailures(Exception):
    """짧은 시간에 너무 많이 틀림"""


def _tag(ip: str) -> str:
    # IP 를 그대로 들고 있지 않으려고 줄인 해시만 씁니다(ai_quota 와 같은 까닭).
    return hashlib.sha256(f"jeju-admin:{ip}".encode()).hexdigest()[:16]


def check_password(given: str | None, expected: str, ip: str, now: float | None = None) -> None:
    """맞으면 그냥 돌아오고, 아니면 위 예외 중 하나를 던집니다."""
    if not expected:
        raise AdminDisabled()
    now = time.monotonic() if now is None else now
    fails = _failures.setdefault(_tag(ip), deque())
    while fails and now - fails[0] > FAIL_SECONDS:
        fails.popleft()
    if len(fails) >= FAIL_LIMIT:
        raise TooManyFailures()
    if not given or not secrets.compare_digest(given.encode(), expected.encode()):
        fails.append(now)
        raise WrongPassword()
