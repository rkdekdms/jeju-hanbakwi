"""제주의 술 주소(내 과제 탐라아라길): 목록과 하나. 누구나 볼 수 있습니다."""

from fastapi import APIRouter, Depends, HTTPException

from constants import SOOL_SOURCE
from repo import get_repo
from schemas import Sool, SoolGroup, SoolList

router = APIRouter(tags=["제주의 술"])


@router.get("/sools", response_model=SoolList)
def list_sools(group: SoolGroup | None = None, repo=Depends(get_repo)):
    items = repo.list_sools(group=group.value if group else None)
    return {"items": items, "total": len(items), "source": SOOL_SOURCE}


@router.get("/sools/{sool_id}", response_model=Sool)
def get_sool(sool_id: str, repo=Depends(get_repo)):
    sool = repo.get_sool(sool_id)
    if sool is None:
        raise HTTPException(status_code=404, detail="술을 찾을 수 없습니다.")
    return sool
