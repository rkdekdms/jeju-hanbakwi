"""AI 음식 추천(GET /sools/pairing)을 아무나 끝없이 쓰지 못하게 세는 곳.

규칙 (docs/api.md "AI 사용 횟수")
- 기기마다 서버 키로 AI 추천을 FREE_USES(3)번까지 무료로 받습니다. 기기는 화면이 만든 번호(X-Device-Id)로 구분합니다.
- 기기 번호를 바꿔 가며 쓰는 것을 막으려고, 같은 IP 는 하루 IP_DAILY_LIMIT 번까지만 무료 AI 를 씁니다.
  (한 교실처럼 여럿이 같은 IP 를 써도 넉넉하게 30번)
- 무료를 다 쓰면 규칙으로 고른 "간단 추천"만 돌려줍니다. 사용자가 자기 키(X-Gemini-Key)를 넣으면 그 키로 AI 추천을 합니다.
  자기 키는 이번 요청에만 쓰고 저장하지도 로그에 남기지도 않습니다(키는 그 기기에만 저장됨).
- 1분에 BURST_LIMIT 번보다 많이 부르면 TooManyRequests(→ 429). 이것은 서버 메모리로 셉니다(서버가 여러 개면 각자 셈).

횟수는 DB 의 ai_usage 표(supabase/migrations/005_ai_usage.sql)에 둡니다. 표가 없거나 DB 가 안 되면
서버 메모리로 대신 셉니다(서버가 다시 켜지면 0 부터) — 그래도 화면은 멈추지 않게 하려는 것입니다.
"""

import hashlib
import logging
import re
import time
from collections import deque
from datetime import date
from functools import partial

from services import gemini
from services.sool_chat import chat
from services.sool_pairing_ai import recommend_with_ai

FREE_USES = 3
IP_DAILY_LIMIT = 30
BURST_LIMIT = 10
BURST_SECONDS = 60

# 기기 번호 · 키는 화면이 보낸 값이라 모양을 확인합니다(이상한 글이 DB 에 쌓이지 않게).
DEVICE_ID = re.compile(r"[A-Za-z0-9-]{8,64}")
API_KEY = re.compile(r"[A-Za-z0-9_\-]{20,100}")

log = logging.getLogger(__name__)

_memory_usage: dict[str, int] = {}
_recent_calls: dict[str, deque] = {}


class TooManyRequests(Exception):
    """짧은 시간에 너무 많이 불렀을 때. 라우터가 429 로 바꿉니다."""


def client_ip(headers: dict, fallback: str) -> str:
    """Vercel 은 진짜 IP 를 X-Forwarded-For 맨 앞에 적어 줍니다. 없으면 접속한 주소."""
    forwarded = headers.get("x-forwarded-for", "")
    return forwarded.split(",")[0].strip() or fallback


def _ip_tag(ip: str) -> str:
    # IP 를 그대로 저장하지 않으려고 줄인 해시만 씁니다.
    return hashlib.sha256(f"jeju-ai:{ip}".encode()).hexdigest()[:16]


def _used(repo, subject: str) -> int:
    try:
        return repo.get_ai_usage(subject)
    except Exception as error:  # 표가 없거나 DB 연결 실패 — 메모리로 대신 셉니다
        log.warning("ai_usage 를 읽지 못해 메모리로 셈: %s", type(error).__name__)
        return _memory_usage.get(subject, 0)


def _add(repo, subject: str) -> None:
    try:
        repo.add_ai_usage(subject)
    except Exception as error:
        log.warning("ai_usage 에 쓰지 못해 메모리로 셈: %s", type(error).__name__)
        _memory_usage[subject] = _memory_usage.get(subject, 0) + 1


def check_burst(ip: str, now: float | None = None) -> None:
    """같은 IP 가 BURST_SECONDS 안에 BURST_LIMIT 번을 넘게 부르면 TooManyRequests."""
    now = time.monotonic() if now is None else now
    calls = _recent_calls.setdefault(_ip_tag(ip), deque())
    while calls and now - calls[0] > BURST_SECONDS:
        calls.popleft()
    if len(calls) >= BURST_LIMIT:
        raise TooManyRequests()
    calls.append(now)


def pair_with_quota(
    food: str,
    sools: list[dict],
    repo,
    *,
    device_id: str | None,
    ip: str,
    own_key: str | None,
    today: date | None = None,
    ask=None,
    recommend=recommend_with_ai,
) -> dict:
    """횟수를 따져 AI 추천(서버 키 · 자기 키) 또는 간단 추천을 하고, 결과에 quota 를 붙여 돌려줍니다.

    recommend: 추천하는 함수. 음식 추천이 기본이고, 선물 고르기(sool_gift)는 같은 모양의 다른 함수를 넣어 무료 횟수를 함께 씁니다.
    """
    check_burst(ip)
    ask = ask or gemini.ask_json  # 테스트가 바꿔 끼울 수 있게 부를 때 찾습니다
    today = today or date.today()
    ip_tag = _ip_tag(ip)
    # 기기 번호가 없거나 이상하면(예: 옛 화면) IP 로 대신 셉니다.
    device = f"device:{device_id}" if device_id and DEVICE_ID.fullmatch(device_id) else f"device:ip-{ip_tag}"
    ip_day = f"ip:{ip_tag}:{today.isoformat()}"
    free_left = max(0, FREE_USES - _used(repo, device))

    key = own_key.strip() if own_key else ""
    if key and API_KEY.fullmatch(key):
        result = recommend(food, sools, ask=partial(ask, api_key=key), enabled=lambda: True)
        key_error = result.pop("key_error", False)
        return {**result, "quota": _quota(free_left, own_key=True, key_error=key_error)}
    if key:  # 모양부터 틀린 키는 구글에 보내지도 않습니다
        result = recommend(food, sools, ask=ask, enabled=lambda: False)
        return {**result, "quota": _quota(free_left, own_key=True, key_error=True)}

    limited = _used(repo, ip_day) >= IP_DAILY_LIMIT
    use_ai = free_left > 0 and not limited and gemini.ai_enabled()
    result = recommend(food, sools, ask=ask, enabled=lambda: use_ai)
    result.pop("key_error", False)  # 서버 키 문제는 사용자 탓이 아니라 알리지 않습니다(로그에만 남음)
    if result["mode"] == "ai":  # AI 가 실제로 답했을 때만 셉니다
        _add(repo, device)
        _add(repo, ip_day)
        free_left -= 1
    return {**result, "quota": _quota(free_left, own_key=False, limited=limited and free_left > 0)}


def _quota(free_left: int, *, own_key: bool, key_error: bool = False, limited: bool = False) -> dict:
    return {"free_total": FREE_USES, "free_left": free_left, "own_key": own_key, "key_error": key_error, "limited": limited}


# ---------- 술 안내 챗봇(POST /sools/chat) ----------
# 한 번 묻고 끝나는 음식 추천과 달리 대화는 여러 번 오가므로, 따로 · 하루 단위로 셉니다.
CHAT_FREE_PER_DAY = 10
CHAT_IP_DAILY_LIMIT = 50


def chat_with_quota(
    messages: list[dict],
    sools: list[dict],
    repo,
    *,
    lang: str,
    device_id: str | None,
    ip: str,
    own_key: str | None,
    today: date | None = None,
    ask=None,
) -> dict:
    """pair_with_quota 와 같은 규칙으로 챗봇 답을 만들고 quota 를 붙입니다."""
    check_burst(ip)
    ask = ask or gemini.ask_json
    day = (today or date.today()).isoformat()
    ip_tag = _ip_tag(ip)
    who = device_id if device_id and DEVICE_ID.fullmatch(device_id) else f"ip-{ip_tag}"
    device_day = f"chat:{who}:{day}"
    ip_day = f"chat-ip:{ip_tag}:{day}"
    free_left = max(0, CHAT_FREE_PER_DAY - _used(repo, device_day))

    key = own_key.strip() if own_key else ""
    if key:
        good = bool(API_KEY.fullmatch(key))
        result = chat(messages, sools, lang, ask=partial(ask, api_key=key), enabled=lambda: good)
        key_error = result.pop("key_error", False) or not good
        return {**result, "quota": _chat_quota(free_left, own_key=True, key_error=key_error)}

    limited = _used(repo, ip_day) >= CHAT_IP_DAILY_LIMIT
    use_ai = free_left > 0 and not limited and gemini.ai_enabled()
    result = chat(messages, sools, lang, ask=ask, enabled=lambda: use_ai)
    result.pop("key_error", False)
    if result["mode"] == "ai":
        _add(repo, device_day)
        _add(repo, ip_day)
        free_left -= 1
    return {**result, "quota": _chat_quota(free_left, own_key=False, limited=limited and free_left > 0)}


def _chat_quota(free_left: int, **flags) -> dict:
    return {**_quota(free_left, **flags), "free_total": CHAT_FREE_PER_DAY}
