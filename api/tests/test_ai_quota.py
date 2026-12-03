"""AI 음식 추천 횟수 제한(services/ai_quota.py · GET /sools/pairing). docs/api.md "AI 사용 횟수"."""

from datetime import date

import pytest

from config import settings
from services import ai_quota, gemini
from tests.fakes import SOOLS, FakeRepo

DEVICE = "device-0001"
KEY = "A" * 39  # 구글 키와 같은 모양의 가짜 키


def answer(prompt, schema, api_key=None):
    """가짜 AI: 늘 오메기술을 고르고, 어떤 키로 불렸는지 남깁니다."""
    answer.keys.append(api_key)
    return {"picks": [{"id": "omegi", "reason": "AI 가 고른 이유"}]}


@pytest.fixture(autouse=True)
def server_key(monkeypatch):
    monkeypatch.setattr(settings, "gemini_api_key", "server-key")
    answer.keys = []


def pair(repo, device=DEVICE, ip="1.2.3.4", own_key=None, ask=answer, today=date(2026, 12, 3)):
    return ai_quota.pair_with_quota("삼겹살", SOOLS, repo, device_id=device, ip=ip, own_key=own_key, ask=ask, today=today)


def test_three_free_ai_then_rule_only():
    repo = FakeRepo()
    lefts = [pair(repo)["quota"]["free_left"] for _ in range(3)]
    assert lefts == [2, 1, 0]
    fourth = pair(repo)
    assert fourth["mode"] == "rule" and fourth["quota"]["free_left"] == 0
    assert all(i["by"] == "rule" for i in fourth["items"])  # 간단 추천은 계속 나옴
    assert len(answer.keys) == 3  # 네 번째는 AI 를 부르지 않음


def test_each_device_has_its_own_three():
    repo = FakeRepo()
    for _ in range(3):
        pair(repo, device="device-aaaa")
    assert pair(repo, device="device-bbbb")["mode"] == "ai"


def test_ai_failure_is_not_counted():
    def broken(prompt, schema, api_key=None):
        raise gemini.AiError("시간 초과")

    repo = FakeRepo()
    result = pair(repo, ask=broken)
    assert result["mode"] == "rule" and result["quota"]["free_left"] == 3


def test_same_ip_daily_limit_blocks_free_ai(monkeypatch):
    monkeypatch.setattr(ai_quota, "IP_DAILY_LIMIT", 2)
    repo = FakeRepo()
    pair(repo, device="device-aaaa")
    pair(repo, device="device-bbbb")
    third = pair(repo, device="device-cccc")
    assert third["mode"] == "rule" and third["quota"]["limited"] is True
    assert pair(repo, device="device-dddd", today=date(2026, 12, 4))["mode"] == "ai"  # 다음 날은 다시


def test_own_key_is_used_and_not_counted():
    repo = FakeRepo()
    for _ in range(3):
        pair(repo)
    result = pair(repo, own_key=KEY)
    assert result["mode"] == "ai" and result["quota"]["own_key"] is True
    assert answer.keys[-1] == KEY
    assert result["quota"]["free_left"] == 0


def test_wrong_own_key_falls_back_and_says_so():
    def rejects(prompt, schema, api_key=None):
        raise gemini.AiKeyError("HTTP 400 키가 맞지 않음")

    result = pair(FakeRepo(), own_key=KEY, ask=rejects)
    assert result["mode"] == "rule" and result["quota"]["key_error"] is True


def test_badly_shaped_key_is_not_sent():
    result = pair(FakeRepo(), own_key="키 아님")
    assert result["quota"]["key_error"] is True and answer.keys == []


def test_missing_device_id_counts_by_ip():
    repo = FakeRepo()
    for _ in range(3):
        pair(repo, device=None)
    assert pair(repo, device="이상한 값!")["quota"]["free_left"] == 0  # 모양이 틀려도 IP 로 셈


def test_counts_in_memory_when_db_table_is_missing():
    class NoTable(FakeRepo):
        def get_ai_usage(self, subject):
            raise RuntimeError("relation ai_usage does not exist")

        add_ai_usage = get_ai_usage

    repo = NoTable()
    assert [pair(repo)["quota"]["free_left"] for _ in range(4)] == [2, 1, 0, 0]


def test_burst_limit_raises():
    for i in range(ai_quota.BURST_LIMIT):
        ai_quota.check_burst("9.9.9.9", now=float(i))
    with pytest.raises(ai_quota.TooManyRequests):
        ai_quota.check_burst("9.9.9.9", now=10.0)
    ai_quota.check_burst("9.9.9.9", now=100.0)  # 1분이 지나면 다시 됨


def test_route_reads_headers_and_returns_quota(client, monkeypatch):
    monkeypatch.setattr(gemini, "ask_json", answer)
    body = client.get("/sools/pairing", params={"food": "삼겹살"}, headers={"X-Device-Id": DEVICE}).json()
    assert body["mode"] == "ai"
    assert body["quota"] == {"free_total": 3, "free_left": 2, "own_key": False, "key_error": False, "limited": False}
    body = client.get("/sools/pairing", params={"food": "삼겹살"}, headers={"X-Gemini-Key": KEY}).json()
    assert body["quota"]["own_key"] is True and answer.keys[-1] == KEY


def test_route_too_many_requests_is_429(client):
    for _ in range(ai_quota.BURST_LIMIT):
        client.get("/sools/pairing", params={"food": "삼겹살"})
    res = client.get("/sools/pairing", params={"food": "삼겹살"})
    assert res.status_code == 429 and "1분" in res.json()["detail"]
