"""제주의 술 주소(내 과제 탐라아라길): 목록 · 음식 궁합 추천 · 취향 추천 · 하나. 누구나 볼 수 있습니다."""

from fastapi import APIRouter, Depends, HTTPException, Query

from constants import SOOL_SOURCE
from repo import get_repo
from schemas import Sool, SoolGroup, SoolList, SoolPairing, SoolTasteResult
from services.sool_pairing import MAX_FOOD_LENGTH
from services.sool_pairing_ai import recommend_with_ai
from services.sool_taste import Scent, Strength, Taste, recommend_by_taste

router = APIRouter(tags=["제주의 술"])


@router.get("/sools", response_model=SoolList)
def list_sools(group: SoolGroup | None = None, repo=Depends(get_repo)):
    items = repo.list_sools(group=group.value if group else None)
    return {"items": items, "total": len(items), "source": SOOL_SOURCE}


# /sools/{sool_id} 보다 먼저 두어야 "pairing" 이 술 id 로 읽히지 않습니다.
@router.get("/sools/pairing", response_model=SoolPairing)
def pair_sools(food: str = Query(max_length=MAX_FOOD_LENGTH, pattern=r"\S"), repo=Depends(get_repo)):
    # pattern: 빈칸만 있는 값은 422 로 돌려보냅니다.
    return recommend_with_ai(food, repo.list_sools(group=None))


# 이것도 /sools/{sool_id} 보다 먼저. 세 값은 정해진 값만 받습니다(그 밖은 422).
@router.get("/sools/taste", response_model=SoolTasteResult)
def taste_sools(strength: Strength, taste: Taste, scent: Scent, repo=Depends(get_repo)):
    return recommend_by_taste(repo.list_sools(group=None), strength, taste, scent)


@router.get("/sools/{sool_id}", response_model=Sool)
def get_sool(sool_id: str, repo=Depends(get_repo)):
    sool = repo.get_sool(sool_id)
    if sool is None:
        raise HTTPException(status_code=404, detail="술을 찾을 수 없습니다.")
    return sool
