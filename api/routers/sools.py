"""제주의 술 주소(내 과제 탐라아라길): 목록 · 음식 궁합 추천 · 취향 추천 · 챗봇 · 하나. 누구나 볼 수 있습니다.

모든 주소가 lang(ko · en)을 받습니다. 고르기는 한국어 원본으로 하고, 돌려주기 직전에만 영어로 바꿉니다.
"""

from fastapi import APIRouter, Depends, Header, HTTPException, Query, Request

from constants import SOOL_SOURCE
from repo import get_repo
from schemas import Lang, Sool, SoolChatReply, SoolChatRequest, SoolGroup, SoolList, SoolPairing, SoolTasteResult
from services.sool_i18n import localize, localize_list, localize_picks
from services.sool_gift import MAX_WISH_LENGTH, recommend_gift_with_ai
from services.sool_pairing import MAX_FOOD_LENGTH
from services.ai_quota import TooManyRequests, chat_with_quota, client_ip, pair_with_quota
from services.sool_phone import with_phone, with_phones
from services.sool_taste import Scent, Strength, Taste, recommend_by_taste

router = APIRouter(tags=["제주의 술"])


@router.get("/sools", response_model=SoolList)
def list_sools(group: SoolGroup | None = None, lang: Lang = Lang.ko, repo=Depends(get_repo)):
    items = localize_list(with_phones(repo.list_sools(group=group.value if group else None)), lang.value)
    return {"items": items, "total": len(items), "source": SOOL_SOURCE}


# /sools/{sool_id} 보다 먼저 두어야 "pairing" 이 술 id 로 읽히지 않습니다.
@router.get("/sools/pairing", response_model=SoolPairing)
def pair_sools(
    request: Request,
    food: str = Query(max_length=MAX_FOOD_LENGTH, pattern=r"\S"),
    lang: Lang = Lang.ko,
    repo=Depends(get_repo),
    x_device_id: str | None = Header(default=None),
    x_gemini_key: str | None = Header(default=None),
):
    # pattern: 빈칸만 있는 값은 422 로 돌려보냅니다. 횟수 세기 · 자기 키는 services/ai_quota.py 가 맡습니다.
    ip = client_ip(request.headers, request.client.host if request.client else "")
    try:
        result = pair_with_quota(
            food, with_phones(repo.list_sools(group=None)), repo, device_id=x_device_id, ip=ip, own_key=x_gemini_key
        )
    except TooManyRequests:
        raise HTTPException(status_code=429, detail="너무 자주 찾았어요. 1분 뒤에 다시 해 주세요.")
    return localize_picks(result, lang.value)


# 선물 고르기. 음식 추천과 같은 무료 횟수 · 자기 키 규칙(ai_quota.pair_with_quota)을 씁니다.
@router.get("/sools/gift", response_model=SoolPairing)
def gift_sools(
    request: Request,
    wish: str = Query(max_length=MAX_WISH_LENGTH, pattern=r"\S"),
    lang: Lang = Lang.ko,
    repo=Depends(get_repo),
    x_device_id: str | None = Header(default=None),
    x_gemini_key: str | None = Header(default=None),
):
    ip = client_ip(request.headers, request.client.host if request.client else "")
    try:
        result = pair_with_quota(
            wish,
            with_phones(repo.list_sools(group=None)),
            repo,
            device_id=x_device_id,
            ip=ip,
            own_key=x_gemini_key,
            recommend=recommend_gift_with_ai,
        )
    except TooManyRequests:
        raise HTTPException(status_code=429, detail="너무 자주 찾았어요. 1분 뒤에 다시 해 주세요.")
    return localize_picks(result, lang.value)


# 이것도 /sools/{sool_id} 보다 먼저. 세 값은 정해진 값만 받습니다(그 밖은 422).
@router.get("/sools/taste", response_model=SoolTasteResult)
def taste_sools(strength: Strength, taste: Taste, scent: Scent, lang: Lang = Lang.ko, repo=Depends(get_repo)):
    return localize_picks(
        recommend_by_taste(with_phones(repo.list_sools(group=None)), strength, taste, scent), lang.value
    )


@router.post("/sools/chat", response_model=SoolChatReply)
def chat_sools(
    body: SoolChatRequest,
    request: Request,
    lang: Lang = Lang.ko,
    repo=Depends(get_repo),
    x_device_id: str | None = Header(default=None),
    x_gemini_key: str | None = Header(default=None),
):
    # 술 안내 챗봇. 횟수 세기 · 자기 키는 services/ai_quota.py, 답 만들기는 services/sool_chat.py 가 맡습니다.
    ip = client_ip(request.headers, request.client.host if request.client else "")
    messages = [{"role": m.role.value, "text": m.text} for m in body.messages]
    try:
        result = chat_with_quota(
            messages, with_phones(repo.list_sools(group=None)), repo,
            lang=lang.value, device_id=x_device_id, ip=ip, own_key=x_gemini_key,
        )
    except TooManyRequests:
        raise HTTPException(status_code=429, detail="너무 자주 물었어요. 1분 뒤에 다시 해 주세요.")
    return {**result, "sools": localize_list(result["sools"], lang.value)}


@router.get("/sools/{sool_id}", response_model=Sool)
def get_sool(sool_id: str, lang: Lang = Lang.ko, repo=Depends(get_repo)):
    sool = repo.get_sool(sool_id)
    if sool is None:
        raise HTTPException(status_code=404, detail="술을 찾을 수 없습니다.")
    return localize(with_phone(sool), lang.value)
