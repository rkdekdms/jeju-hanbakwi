"""관리자 모드의 술 일: 찾기 · 새 id 정하기 · 넣기 · 고치기 · 숨기기 · 되살리기. (/admin/sools…)

DB 는 repo 함수로만 다룹니다. 화면에 보내기 전 전화번호를 붙이는 것(with_phone)은 공개 주소와 같습니다.
영어 글(api/data/sools_en.json)은 그대로라, 관리자가 고친 한국어는 영어 화면에 바로 나오지 않습니다.
"""

import re

from services.paging import paginate
from services.sool_phone import with_phone, with_phones

STATUSES = ("all", "visible", "hidden")


class SoolNotFound(Exception):
    pass


class DbNotReady(Exception):
    """DB 에 006_sool_admin.sql(hidden · phone 칸)을 아직 실행하지 않음. 라우터가 503 으로 바꿉니다."""


def _write(action):
    """DB 에 쓰다가 칸이 없다는 오류가 나면 DbNotReady 로 바꿔, 화면에 할 일을 알려 줍니다."""
    try:
        return action()
    except Exception as error:
        if "column" in str(error).lower():
            raise DbNotReady() from error
        raise


def _squash(text: str) -> str:
    return re.sub(r"\s+", "", text).lower()


def search(sools: list[dict], q: str = "", status: str = "all") -> list[dict]:
    """이름 · 양조장 · 주종 · 주소에 q 가 들어간 술. 띄어쓰기 · 대소문자는 무시합니다. status 로 숨김 여부를 거릅니다."""
    wanted = _squash(q)
    out = []
    for s in sools:
        hidden = bool(s.get("hidden"))
        if (status == "visible" and hidden) or (status == "hidden" and not hidden):
            continue
        haystack = _squash(" ".join(str(s.get(k) or "") for k in ("name", "brewery", "kind", "address")))
        if wanted in haystack:
            out.append(s)
    return out


def new_id(existing: list[dict]) -> str:
    """jeju-001 … 처럼 이어지는 다음 번호. 기존 id 와 겹치지 않게 가장 큰 번호 + 1."""
    numbers = [int(m.group(1)) for s in existing if (m := re.fullmatch(r"jeju-(\d+)", s["id"]))]
    return f"jeju-{(max(numbers) if numbers else 0) + 1:03d}"


def admin_view(sool: dict) -> dict:
    """화면에 보낼 모양: 전화번호를 붙이고 hidden 을 꼭 넣습니다(006 칸이 없던 DB 의 줄도)."""
    return {**with_phone(sool), "hidden": bool(sool.get("hidden"))}


def list_for_admin(repo, q: str = "", group: str | None = None, status: str = "all") -> list[dict]:
    return [admin_view(s) for s in search(with_phones(repo.list_all_sools(group)), q, status)]


def page_for_admin(repo, q: str = "", group: str | None = None, status: str = "all", cursor: str | None = None, limit: int = 20) -> dict:
    """찾은 술을 limit 개씩(services/paging.py). 커서가 망가졌으면 BadCursor."""
    return paginate(list_for_admin(repo, q, group, status), "id", cursor, limit)


def create(repo, fields: dict) -> dict:
    sool = {**fields, "id": new_id(repo.list_all_sools(None)), "hidden": False}
    return admin_view(_write(lambda: repo.create_sool(sool)))


def update(repo, sool_id: str, fields: dict) -> dict:
    sool = _write(lambda: repo.update_sool(sool_id, fields))
    if sool is None:
        raise SoolNotFound()
    return admin_view(sool)


def set_hidden(repo, sool_id: str, hidden: bool) -> dict:
    return update(repo, sool_id, {"hidden": hidden})
