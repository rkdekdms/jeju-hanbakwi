"""술 안내 챗봇(services/sool_chat.py · ai_quota.chat_with_quota · POST /sools/chat). 진짜 AI 대신 가짜 답."""

from config import settings
from services import ai_quota, gemini
from services.sool_chat import build_prompt, chat, rule_reply
from tests.fakes import SOOLS, FakeRepo

DEVICE = "device-abcdef12"
KEY = "AIzaFakeKeyForTests_1234567890"


def fake_ask(answer):
    calls = []

    def ask(prompt, schema, **kwargs):
        calls.append({"prompt": prompt, **kwargs})
        return answer

    ask.calls = calls
    return ask


def ask_once(text):
    return [{"role": "user", "text": text}]


def test_ai_reply_keeps_only_known_sools():
    ask = fake_ask({"reply": "고소리술은 깔끔해요.", "sool_ids": ["gosori", "없는-술", "gosori", "omegi"]})
    result = chat(ask_once("깔끔한 술?"), SOOLS, "ko", ask=ask, enabled=lambda: True)
    assert result["mode"] == "ai"
    assert result["reply"] == "고소리술은 깔끔해요."
    assert [s["id"] for s in result["sools"]] == ["gosori", "omegi"]


def test_prompt_has_talk_catalog_and_language():
    messages = [{"role": "user", "text": "고소리술?"}, {"role": "bot", "text": "증류주예요."},
                {"role": "user", "text": "회랑?"}]
    prompt = build_prompt(messages, SOOLS, "en")
    assert "사용자: 고소리술?" in prompt and "안내자: 증류주예요." in prompt
    assert "gosori | 고소리술 | 증류주 | 40도" in prompt
    assert "영어" in prompt


def test_ai_failure_or_empty_reply_falls_back_to_rule():
    def broken(prompt, schema):
        raise gemini.AiError("Timeout")

    assert chat(ask_once("고소리술 알려줘"), SOOLS, "ko", ask=broken, enabled=lambda: True)["mode"] == "rule"
    empty = fake_ask({"reply": "  ", "sool_ids": []})
    assert chat(ask_once("고소리술"), SOOLS, "ko", ask=empty, enabled=lambda: True)["mode"] == "rule"


def test_rule_reply_by_sool_name_food_or_help():
    by_name = rule_reply("고소리 술은 어떤 술이야?", SOOLS, "ko")
    assert [s["id"] for s in by_name["sools"]] == ["gosori"] and "40%" in by_name["reply"]

    by_food = rule_reply("삼겹살이랑 뭐가 좋아?", SOOLS, "ko")
    assert "gyul-wine" in [s["id"] for s in by_food["sools"]]

    other = rule_reply("안녕", SOOLS, "en")
    assert other["sools"] == [] and "Try" in other["reply"]


def test_free_chats_per_day_then_rule(monkeypatch):
    monkeypatch.setattr(settings, "gemini_api_key", "server-key")
    monkeypatch.setattr(ai_quota, "CHAT_FREE_PER_DAY", 2)
    monkeypatch.setattr(ai_quota, "BURST_LIMIT", 100)
    repo, ask = FakeRepo(), fake_ask({"reply": "좋아요", "sool_ids": []})
    modes = [
        ai_quota.chat_with_quota(ask_once("술?"), SOOLS, repo, lang="ko", device_id=DEVICE, ip="1.1.1.1",
                                 own_key=None, ask=ask)
        for _ in range(3)
    ]
    assert [m["mode"] for m in modes] == ["ai", "ai", "rule"]
    assert modes[0]["quota"]["free_total"] == 2 and modes[-1]["quota"]["free_left"] == 0
    # 음식 추천의 무료 횟수와는 따로 셉니다.
    assert not any(k.startswith("device:") for k in repo.ai_usage)


def test_own_key_is_used_and_bad_key_is_flagged():
    repo, ask = FakeRepo(), fake_ask({"reply": "네", "sool_ids": []})
    good = ai_quota.chat_with_quota(ask_once("술?"), SOOLS, repo, lang="ko", device_id=DEVICE, ip="1.1.1.1",
                                    own_key=KEY, ask=ask)
    assert good["mode"] == "ai" and good["quota"]["own_key"] and ask.calls[0]["api_key"] == KEY
    assert repo.ai_usage == {}

    bad = ai_quota.chat_with_quota(ask_once("술?"), SOOLS, repo, lang="ko", device_id=DEVICE, ip="1.1.1.1",
                                   own_key="짧음", ask=ask)
    assert bad["mode"] == "rule" and bad["quota"]["key_error"]
    assert len(ask.calls) == 1  # 모양이 틀린 키는 보내지 않음


def test_route_answers_by_rule_without_ai(client):
    res = client.post("/sools/chat", json={"messages": ask_once("고소리술 알려줘")}, headers={"X-Device-Id": DEVICE})
    body = res.json()
    assert res.status_code == 200
    assert body["mode"] == "rule" and body["sools"][0]["id"] == "gosori"
    assert body["quota"]["free_total"] == ai_quota.CHAT_FREE_PER_DAY


def test_route_rejects_bad_bodies(client):
    assert client.post("/sools/chat", json={"messages": []}).status_code == 422
    assert client.post("/sools/chat", json={"messages": [{"role": "bot", "text": "안녕"}]}).status_code == 422
    assert client.post("/sools/chat", json={"messages": ask_once("가" * 201)}).status_code == 422
    assert client.post("/sools/chat", json={"messages": ask_once("   ")}).status_code == 422
    assert client.post("/sools/chat", json={"messages": ask_once("술") * 11}).status_code == 422


def test_route_too_many_requests_is_429(client):
    for _ in range(ai_quota.BURST_LIMIT):
        client.post("/sools/chat", json={"messages": ask_once("술")})
    assert client.post("/sools/chat", json={"messages": ask_once("술")}).status_code == 429
