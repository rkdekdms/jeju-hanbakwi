"""경험하기 체험 주소(/experiences): 술 빚기 · 증류 체험을 하는 곳 목록 · 한 곳. 숨긴 곳은 나오지 않습니다.

주소는 받아 넘기고 돌려주기만 하고, 일은 services/experiences.py 가 맡습니다.
"""

from fastapi import APIRouter, Depends, HTTPException

from repo import get_repo
from schemas import ExperienceList, ExperiencePlace, Lang
from services import experiences

router = APIRouter(prefix="/experiences", tags=["경험하기"])


@router.get("", response_model=ExperienceList)
def list_places(lang: Lang = Lang.ko, repo=Depends(get_repo)):
    return experiences.public_list(repo, lang.value)


@router.get("/{slug}", response_model=ExperiencePlace)
def get_place(slug: str, lang: Lang = Lang.ko, repo=Depends(get_repo)):
    try:
        return experiences.public_get(repo, slug, lang.value)
    except experiences.PlaceNotFound:
        raise HTTPException(status_code=404, detail="체험하는 곳을 찾을 수 없습니다.")
