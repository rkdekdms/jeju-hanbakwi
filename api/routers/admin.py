"""관리자 주소(/admin/…): 술 · 체험하는 곳 찾기 · 넣기 · 고치기 · 숨기기 · 되살리기.

모든 주소가 X-Admin-Password 헤더를 확인합니다(deps.require_admin). 주소는 받아 넘기고 돌려주기만 하고,
일은 services/sool_admin.py, DB 는 repo.py 가 맡습니다.
"""

from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, Query, status

from deps import require_admin
from repo import get_repo
from schemas import (
    AdminAiApplied,
    AdminAiApplyRequest,
    AdminAiPlan,
    AdminAiRequest,
    AdminExperience,
    AdminExperienceList,
    AdminSool,
    AdminSoolList,
    ExperienceCreate,
    ExperienceInput,
    SoolGroup,
    SoolInput,
)
from services import admin_ai, experiences, gemini, sool_admin
from services.paging import BadCursor

router = APIRouter(prefix="/admin", tags=["관리자"], dependencies=[Depends(require_admin)])

NOT_FOUND = "술을 찾을 수 없습니다."
DB_NOT_READY = "DB 에 supabase/migrations/006_sool_admin.sql 을 먼저 실행해 주세요."
BAD_CURSOR = "cursor 가 맞지 않습니다. 처음부터 다시 찾아 주세요."

# 찾기 주소의 쪽 나누기(커서). limit 은 한 번에 받을 줄 수.
Cursor = Query(default=None, max_length=200)
Limit = Query(default=20, ge=1, le=100)


def _page(action):
    try:
        return action()
    except BadCursor:
        raise HTTPException(status_code=400, detail=BAD_CURSOR)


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
    cursor: str | None = Cursor,
    limit: int = Limit,
    repo=Depends(get_repo),
):
    return _page(lambda: sool_admin.page_for_admin(repo, q, group.value if group else None, status_, cursor, limit))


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


# ---------- 경험하기 체험 ----------
PLACE_NOT_FOUND = "체험하는 곳을 찾을 수 없습니다."
SLUG_TAKEN = "이미 쓰는 주소(slug)입니다. 다른 이름을 적어 주세요."
EXPERIENCE_DB_NOT_READY = "DB 에 supabase/migrations/007_experiences.sql 을 먼저 실행해 주세요."


def _run_place(action):
    """체험 서비스의 예외를 HTTP 오류로(없는 곳 404, 겹치는 slug 409, DB 준비 안 됨 503)."""
    try:
        return action()
    except experiences.PlaceNotFound:
        raise HTTPException(status_code=404, detail=PLACE_NOT_FOUND)
    except experiences.SlugTaken:
        raise HTTPException(status_code=409, detail=SLUG_TAKEN)
    except experiences.DbNotReady:
        raise HTTPException(status_code=503, detail=EXPERIENCE_DB_NOT_READY)


@router.get("/experiences", response_model=AdminExperienceList)
def list_experiences(
    q: str = Query(default="", max_length=60),
    status_: Literal["all", "visible", "hidden"] = Query(default="all", alias="status"),
    cursor: str | None = Cursor,
    limit: int = Limit,
    repo=Depends(get_repo),
):
    return _page(lambda: experiences.page_for_admin(repo, q, status_, cursor, limit))


@router.post("/experiences", response_model=AdminExperience, status_code=status.HTTP_201_CREATED)
def create_experience(body: ExperienceCreate, repo=Depends(get_repo)):
    return _run_place(lambda: experiences.create(repo, body.model_dump()))


@router.put("/experiences/{slug}", response_model=AdminExperience)
def update_experience(slug: str, body: ExperienceInput, repo=Depends(get_repo)):
    return _run_place(lambda: experiences.update(repo, slug, body.model_dump()))


@router.delete("/experiences/{slug}", response_model=AdminExperience)
def hide_experience(slug: str, repo=Depends(get_repo)):
    """지우기 = 숨기기. 경험하기 화면에서만 빠지고 되살릴 수 있습니다."""
    return _run_place(lambda: experiences.set_hidden(repo, slug, True))


@router.post("/experiences/{slug}/restore", response_model=AdminExperience)
def restore_experience(slug: str, repo=Depends(get_repo)):
    return _run_place(lambda: experiences.set_hidden(repo, slug, False))


# ---------- AI 명령 ----------
AI_OFF = "AI 를 쓸 수 없습니다. 서버의 GEMINI_API_KEY 를 확인해 주세요."


@router.post("/ai/plan", response_model=AdminAiPlan)
def ai_plan(body: AdminAiRequest, repo=Depends(get_repo)):
    """말을 일 목록으로 바꿔 보여 줍니다. DB 는 바꾸지 않습니다."""
    if not gemini.ai_enabled():
        raise HTTPException(status_code=503, detail=AI_OFF)
    try:
        return admin_ai.plan(repo, body.message)
    except gemini.AiError:
        raise HTTPException(status_code=503, detail=AI_OFF)


@router.post("/ai/apply", response_model=AdminAiApplied)
def ai_apply(body: AdminAiApplyRequest, repo=Depends(get_repo)):
    """관리자가 확인한 일만 반영합니다(서버에서 다시 검사)."""
    return {"results": admin_ai.apply(repo, [a.model_dump() for a in body.actions])}
