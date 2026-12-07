"""관리자 주소(/admin/…): 술 찾기 · 넣기 · 고치기 · 숨기기 · 되살리기.

모든 주소가 X-Admin-Password 헤더를 확인합니다(deps.require_admin). 주소는 받아 넘기고 돌려주기만 하고,
일은 services/sool_admin.py, DB 는 repo.py 가 맡습니다.
"""

from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, Query, status

from deps import require_admin
from repo import get_repo
from schemas import AdminSool, AdminSoolList, SoolGroup, SoolInput
from services import sool_admin

router = APIRouter(prefix="/admin", tags=["관리자"], dependencies=[Depends(require_admin)])

NOT_FOUND = "술을 찾을 수 없습니다."
DB_NOT_READY = "DB 에 supabase/migrations/006_sool_admin.sql 을 먼저 실행해 주세요."


def _run(action):
    """서비스의 예외를 HTTP 오류로 바꿉니다(없는 술 404, DB 준비 안 됨 503)."""
    try:
        return action()
    except sool_admin.SoolNotFound:
        raise HTTPException(status_code=404, detail=NOT_FOUND)
    except sool_admin.DbNotReady:
        raise HTTPException(status_code=503, detail=DB_NOT_READY)


@router.get("/check")
def check():
    """비밀번호가 맞는지만 확인(관리자 화면의 '들어가기')."""
    return {"ok": True}


@router.get("/sools", response_model=AdminSoolList)
def list_sools(
    q: str = Query(default="", max_length=60),
    group: SoolGroup | None = None,
    status_: Literal["all", "visible", "hidden"] = Query(default="all", alias="status"),
    repo=Depends(get_repo),
):
    items = sool_admin.list_for_admin(repo, q, group.value if group else None, status_)
    return {"items": items, "total": len(items)}


@router.post("/sools", response_model=AdminSool, status_code=status.HTTP_201_CREATED)
def create_sool(body: SoolInput, repo=Depends(get_repo)):
    return _run(lambda: sool_admin.create(repo, body.model_dump()))


@router.put("/sools/{sool_id}", response_model=AdminSool)
def update_sool(sool_id: str, body: SoolInput, repo=Depends(get_repo)):
    return _run(lambda: sool_admin.update(repo, sool_id, body.model_dump()))


@router.delete("/sools/{sool_id}", response_model=AdminSool)
def hide_sool(sool_id: str, repo=Depends(get_repo)):
    """지우기 = 숨기기. DB 에서 없애지 않으므로 되살릴 수 있습니다."""
    return _run(lambda: sool_admin.set_hidden(repo, sool_id, True))


@router.post("/sools/{sool_id}/restore", response_model=AdminSool)
def restore_sool(sool_id: str, repo=Depends(get_repo)):
    return _run(lambda: sool_admin.set_hidden(repo, sool_id, False))
