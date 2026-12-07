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


class AiKeyError(AiError):
    """키가 틀렸을 때(구글이 400 · 401 · 403). 사용자가 넣은 자기 키가 틀렸다고 화면에 알리려고 따로 둡니다."""


def ai_enabled() -> bool:
    return bool(settings.gemini_api_key)


def ask_json(prompt: str, schema: dict, timeout: float = TIMEOUT_SECONDS, api_key: str | None = None, model: str | None = None) -> dict:
    """prompt 를 보내고, schema 모양의 JSON 답을 dict 로 돌려줍니다. 실패하면 AiError.

    timeout: 화면이 기다리는 추천은 기본 12초. 사람이 돌리는 번역 도구처럼 오래 걸려도 되는 곳은 늘려 씁니다.
    model: 쓸 모델 이름. 없으면 GEMINI_MODEL.
    api_key: 사용자가 화면에 넣은 자기 키(무료 3번을 다 쓴 뒤). 없으면 서버 키. 받은 키는 이번 한 번만 쓰고 어디에도 남기지 않습니다.
    """
    key = api_key or settings.gemini_api_key
    if not key:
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
            API_URL.format(model=model or settings.gemini_model),
            headers={"x-goog-api-key": key},
            json=body,
            timeout=timeout,
        )
        if res.status_code != 200:
            # 구글이 돌려준 오류 문장(키는 들어 있지 않음)을 남겨, 배포 로그만 보고도 원인을 알 수 있게 합니다.
            reason = res.json().get("error", {}).get("message", "") if "json" in res.headers.get("content-type", "") else ""
            if res.status_code in (400, 401, 403) and ("API key" in reason or res.status_code != 400):
                raise AiKeyError(f"HTTP {res.status_code} 키가 맞지 않음")
            raise AiError(f"HTTP {res.status_code} {reason[:160]}")
        text = res.json()["candidates"][0]["content"]["parts"][0]["text"]
        return json.loads(text)
    except (httpx.HTTPError, KeyError, IndexError, ValueError) as error:
        # 키 값이 섞여 나가지 않도록 오류의 종류만 남깁니다.
        raise AiError(type(error).__name__) from error
