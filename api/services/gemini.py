"""Gemini(구글 AI)에 묻고 JSON 답을 받는 유일한 곳.

왜 라이브러리 없이 httpx 로: 서버에 이미 있는 httpx 하나로 충분하고, 무엇을 보내고 받는지 그대로 보입니다.
키는 api/.env 의 GEMINI_API_KEY 에만 둡니다. 화면(web, app)은 AI 를 직접 부르지 않고 우리 서버를 거칩니다.
"""

import json

import httpx

from config import settings

API_URL = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
TIMEOUT_SECONDS = 12  # 넘으면 포기하고 규칙 결과만 돌려줍니다(화면이 오래 기다리지 않게)


class AiError(Exception):
    """AI 를 쓸 수 없을 때(키 없음 · 네트워크 · 시간 초과 · 이상한 답). 부르는 쪽은 규칙으로 돌아갑니다."""


def ai_enabled() -> bool:
    return bool(settings.gemini_api_key)


def ask_json(prompt: str, schema: dict, timeout: float = TIMEOUT_SECONDS) -> dict:
    """prompt 를 보내고, schema 모양의 JSON 답을 dict 로 돌려줍니다. 실패하면 AiError.

    timeout: 화면이 기다리는 추천은 기본 12초. 사람이 돌리는 번역 도구처럼 오래 걸려도 되는 곳은 늘려 씁니다.
    """
    if not ai_enabled():
        raise AiError("GEMINI_API_KEY 가 없습니다.")
    body = {
        "contents": [{"role": "user", "parts": [{"text": prompt}]}],
        "generationConfig": {
            "responseMimeType": "application/json",
            "responseSchema": schema,
            "temperature": 0.4,
        },
    }
    try:
        res = httpx.post(
            API_URL.format(model=settings.gemini_model),
            headers={"x-goog-api-key": settings.gemini_api_key},
            json=body,
            timeout=timeout,
        )
        if res.status_code != 200:
            # 구글이 돌려준 오류 문장(키는 들어 있지 않음)을 남겨, 배포 로그만 보고도 원인을 알 수 있게 합니다.
            reason = res.json().get("error", {}).get("message", "") if "json" in res.headers.get("content-type", "") else ""
            raise AiError(f"HTTP {res.status_code} {reason[:160]}")
        text = res.json()["candidates"][0]["content"]["parts"][0]["text"]
        return json.loads(text)
    except (httpx.HTTPError, KeyError, IndexError, ValueError) as error:
        # 키 값이 섞여 나가지 않도록 오류의 종류만 남깁니다.
        raise AiError(type(error).__name__) from error
