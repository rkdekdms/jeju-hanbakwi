"""경험하기 체험(술 빚기 · 증류 체험을 하는 곳) 일: 공개 목록 · 한 곳 · 영어로 바꾸기 · 관리자 찾기 · 넣기 · 고치기 · 숨기기.

자료는 DB(experience_places, supabase/migrations/007_experiences.sql)에 있고 repo 함수로만 읽고 씁니다.
007 을 아직 실행하지 않은 DB 라면 api/data/experiences.json(처음 넣는 4곳과 같은 자료)으로 답해, 공개 화면이 죽지 않게 합니다.
영어 글은 api/data/experiences_en.json 에 slug 별로 미리 옮겨 둔 것만 씁니다(술의 sools_en.json 과 같은 방식).
그래서 관리자가 고친 한국어는 영어 화면에 바로 나오지 않고, 전화 · 링크처럼 옮길 필요 없는 사실은 언제나 DB 값을 씁니다.
"""

import json
import re
from functools import lru_cache
from pathlib import Path

from services.paging import paginate

DATA = Path(__file__).resolve().parent.parent / "data"
SEED_FILE = DATA / "experiences.json"
EN_FILE = DATA / "experiences_en.json"
TABLE = "experience_places"

# 영어로 바꾸는 글 칸(통째로 바꿈). 사진은 설명 · 출처 글만, 프로그램은 수가 같을 때만 차례대로 바꿉니다.
TRANSLATED_FIELDS = ("name", "area", "kinds", "intro", "address", "booking", "amenities")


class PlaceNotFound(Exception):
    pass


class SlugTaken(Exception):
    pass


class DbNotReady(Exception):
    """DB 에 007_experiences.sql 을 아직 실행하지 않음. 라우터가 503 으로 바꿉니다."""


@lru_cache
def seed_places() -> tuple[dict, ...]:
    return tuple(json.loads(SEED_FILE.read_text(encoding="utf-8")))


@lru_cache
def english_table() -> dict[str, dict]:
    return json.loads(EN_FILE.read_text(encoding="utf-8")) if EN_FILE.exists() else {}


def _no_table(error: Exception) -> bool:
    return TABLE in str(error)


def all_places(repo) -> list[dict]:
    """숨긴 곳까지 순서대로. 표가 없으면 기본 자료(모두 보이는 곳)."""
    try:
        return repo.list_experiences()
    except Exception as error:
        if _no_table(error):
            return [{**p, "sort_order": i + 1} for i, p in enumerate(seed_places())]
        raise


def localize(place: dict, lang: str, table: dict[str, dict] | None = None) -> dict:
    """lang 이 "en" 이면 영어가 있는 글만 바꾼 새 dict. 한국어에서 프로그램 수가 바뀌었으면 프로그램은 한국어 그대로."""
    if lang != "en":
        return place
    english = (table if table is not None else english_table()).get(place.get("slug"), {})
    out = {**place, **{k: english[k] for k in TRANSLATED_FIELDS if english.get(k)}}
    if place.get("photo") and english.get("photo"):
        out["photo"] = {**place["photo"], **english["photo"]}
    programs = place.get("programs") or []
    if programs and len(english.get("programs") or []) == len(programs):
        out["programs"] = [{**p, **e} for p, e in zip(programs, english["programs"])]
    return out


def public_list(repo, lang: str = "ko") -> dict:
    items = [localize(p, lang) for p in all_places(repo) if not p.get("hidden")]
    return {"items": items, "total": len(items), "checked": max((p.get("checked") or "" for p in items), default="")}


def public_get(repo, slug: str, lang: str = "ko") -> dict:
    place = next((p for p in all_places(repo) if p["slug"] == slug and not p.get("hidden")), None)
    if place is None:
        raise PlaceNotFound()
    return localize(place, lang)


# ---------- 관리자 ----------
def _squash(text: str) -> str:
    return re.sub(r"\s+", "", text).lower()


def search(places: list[dict], q: str = "", status: str = "all") -> list[dict]:
    """곳 이름 · 지역 · 꼬리표 · 프로그램 이름에 q 가 들어간 곳. 띄어쓰기 · 대소문자는 무시하고, status 로 숨김 여부를 거릅니다."""
    wanted = _squash(q)
    out = []
    for p in places:
        hidden = bool(p.get("hidden"))
        if (status == "visible" and hidden) or (status == "hidden" and not hidden):
            continue
        words = [p.get("name", ""), p.get("area", ""), *p.get("kinds", []), *(g.get("title", "") for g in p.get("programs", []))]
        if wanted in _squash(" ".join(words)):
            out.append({**p, "hidden": hidden})
    return out


def list_for_admin(repo, q: str = "", status: str = "all") -> list[dict]:
    return search(all_places(repo), q, status)


def page_for_admin(repo, q: str = "", status: str = "all", cursor: str | None = None, limit: int = 20) -> dict:
    """찾은 곳을 limit 개씩(services/paging.py). 커서가 망가졌으면 BadCursor."""
    return paginate(list_for_admin(repo, q, status), "slug", cursor, limit)


def _write(action):
    """표가 없다는 오류는 DbNotReady 로 바꿔, 화면에 할 일(007 실행)을 알려 줍니다."""
    try:
        return action()
    except Exception as error:
        if _no_table(error):
            raise DbNotReady() from error
        raise


def create(repo, fields: dict) -> dict:
    """새 곳. 사진 · 편의 정보는 출처가 있는 자료라 비워 두고(화면은 없이 그림), slug 가 겹치면 SlugTaken."""
    if any(p["slug"] == fields["slug"] for p in _write(repo.list_experiences)):
        raise SlugTaken()
    place = {**fields, "photo": None, "amenities": None, "hidden": False}
    return {**_write(lambda: repo.create_experience(place)), "hidden": False}


def update(repo, slug: str, fields: dict) -> dict:
    place = _write(lambda: repo.update_experience(slug, fields))
    if place is None:
        raise PlaceNotFound()
    return {**place, "hidden": bool(place.get("hidden"))}


def set_hidden(repo, slug: str, hidden: bool) -> dict:
    return update(repo, slug, {"hidden": hidden})
