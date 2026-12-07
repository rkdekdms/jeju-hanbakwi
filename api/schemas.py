"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from enum import Enum
from typing import Literal

from pydantic import BaseModel, Field, field_validator

from constants import SOOL_GROUPS


class Spot(BaseModel):
    id: int
    title: str
    category: str
    area: str
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None       # 사진 출처 표시 (저작자 · 라이선스)
    image_source_url: str | None = None   # 사진 원본 설명 쪽 주소
    overview: str = ""
    one_liner: str = ""
    theme_tags: list[str] = []
    indoor: bool = False


class SpotList(BaseModel):
    items: list[Spot]
    total: int
    page: int
    size: int


class Meta(BaseModel):
    themes: list[str]
    areas: list[str]
    categories: list[str]


# ---------- 내 과제(탐라아라길): 제주의 술 ----------

# 갈래 이름만 받도록 constants.SOOL_GROUPS 로 고르기 목록을 만듭니다. 다른 값이 오면 FastAPI 가 422 를 돌려줍니다.
SoolGroup = Enum("SoolGroup", {g: g for g in SOOL_GROUPS}, type=str)


class Lang(str, Enum):
    """술 글의 언어(docs/api.md "술 주소의 언어"). 다른 값이 오면 422."""

    ko = "ko"
    en = "en"


class Sool(BaseModel):
    id: str
    name: str
    kind: str                      # 원본 주종 그대로 (예: "탁주(고도)")
    abv: float | None = None       # 도수(%)
    volume_ml: int | None = None
    intro: str = ""
    feature: str = ""
    brewery: str
    address: str = ""
    homepage: str = ""
    phone: str = ""                # 양조장 문의 전화 (예: "064-767-9800")
    awards: list[str] = []
    lat: float | None = None               # 양조장 좌표 (주소를 바꾼 값)
    lng: float | None = None
    location_precision: str = ""           # 건물 · 도로 · 동네
    image_url: str | None = None           # 웹의 상품 사진 경로 (파일이 없을 수 있음)
    image_source_url: str | None = None    # 사진 출처 쪽 주소


class SoolSource(BaseModel):
    name: str
    url: str
    version: str
    license: str
    picked: str


class SoolList(BaseModel):
    items: list[Sool]
    total: int
    source: SoolSource


class SoolPick(BaseModel):
    sool: Sool
    score: int                     # 3 = AI 추천, 2 = 특징에 음식이 그대로 나옴, 1 = 같은 음식 갈래
    by: str                        # 누가 골랐나: "ai" 또는 "rule"
    reason: str                    # 화면에 그대로 보여 줄 이유 문장


class AiQuota(BaseModel):
    """AI 음식 추천을 얼마나 더 쓸 수 있는지(docs/api.md "AI 사용 횟수")."""

    free_total: int                # 기기마다 무료 횟수(3)
    free_left: int                 # 남은 무료 횟수
    own_key: bool                  # 이번 요청에 사용자 자기 키를 썼나
    key_error: bool = False        # 자기 키가 틀려 AI 를 못 씀
    limited: bool = False          # 같은 IP 하루 한도를 넘어 무료 AI 를 못 씀


class SoolPairing(BaseModel):
    food: str
    mode: str                      # "ai" = AI 추천이 들어감, "rule" = 규칙으로만 고름
    families: list[str]            # 음식이 속한 갈래 (예: ["해산물"])
    items: list[SoolPick]
    total: int
    quota: AiQuota | None = None


class SoolTastePick(BaseModel):
    sool: Sool
    score: int
    reasons: list[str]             # 점수를 받은 까닭(화면에 그대로 보여 줌)


class SoolTasteResult(BaseModel):
    items: list[SoolTastePick]     # 점수가 높은 술부터 5가지까지
    total: int


class ChatRole(str, Enum):
    user = "user"
    bot = "bot"


class ChatMessage(BaseModel):
    role: ChatRole
    text: str = Field(min_length=1, max_length=200, pattern=r"\S")


class SoolChatRequest(BaseModel):
    """대화의 최근 10개까지. 길이를 막아 AI 에 보내는 글이 끝없이 길어지지 않게 합니다."""

    messages: list[ChatMessage] = Field(min_length=1, max_length=10)

    @field_validator("messages")
    @classmethod
    def last_is_user(cls, messages: list[ChatMessage]) -> list[ChatMessage]:
        if messages[-1].role != ChatRole.user:
            raise ValueError("마지막 메시지는 사용자 질문이어야 합니다.")
        return messages


class SoolChatReply(BaseModel):
    reply: str                     # 챗봇의 답(화면에 그대로)
    mode: str                      # "ai" 또는 "rule"
    sools: list[Sool]              # 답에서 이야기한 술(3가지까지, DB 에 있는 것만)
    quota: AiQuota | None = None


# ---------- 관리자 모드: 술 고치기 (docs/api.md "관리자") ----------


class SoolInput(BaseModel):
    """관리자가 넣거나 고치는 술. 길이 · 범위를 막아 이상한 값이 DB 에 들어가지 않게 합니다."""

    name: str = Field(min_length=1, max_length=60, pattern=r"\S")
    kind: str = Field(min_length=1, max_length=30, pattern=r"\S")   # 예: "탁주(고도)". 앞글자로 갈래를 나눕니다
    abv: float | None = Field(default=None, ge=0, le=100)
    volume_ml: int | None = Field(default=None, ge=1, le=20000)
    intro: str = Field(default="", max_length=3000)
    feature: str = Field(default="", max_length=3000)
    brewery: str = Field(min_length=1, max_length=60, pattern=r"\S")
    address: str = Field(default="", max_length=200)
    homepage: str = Field(default="", max_length=300, pattern=r"^$|^https?://\S+$")
    phone: str = Field(default="", max_length=30, pattern=r"^[0-9+\-() ]*$")
    awards: list[str] = Field(default=[], max_length=30)
    lat: float | None = Field(default=None, ge=-90, le=90)
    lng: float | None = Field(default=None, ge=-180, le=180)

    @field_validator("name", "kind", "brewery", "address", "homepage", "phone")
    @classmethod
    def strip(cls, value: str) -> str:
        return value.strip()

    @field_validator("awards")
    @classmethod
    def clean_awards(cls, awards: list[str]) -> list[str]:
        # 빈 줄은 버리고, 한 줄은 100자까지만 받습니다.
        cleaned = [a.strip() for a in awards if a.strip()]
        if any(len(a) > 100 for a in cleaned):
            raise ValueError("수상 한 줄은 100자까지입니다.")
        return cleaned


class AdminSool(Sool):
    hidden: bool = False           # 숨긴 술(지도 · 추천에 안 나옴)


class AdminSoolList(BaseModel):
    items: list[AdminSool]
    total: int                     # 찾은 전체 수(이번 쪽만이 아니라)
    next_cursor: str | None = None # 다음 쪽을 부를 커서. 마지막 쪽이면 null


# ---------- 경험하기 체험 (/experiences, /admin/experiences) ----------
class ExperiencePhoto(BaseModel):
    kind: str                      # official(공식 사진) · place(무료 사진) · product(상품 사진)
    src: str                       # 웹 public 안의 경로
    alt: str
    credit: str
    license: str
    page: str                      # 원본 쪽 주소


class ExperienceProgram(BaseModel):
    title: str
    what: str = ""
    duration: str = ""
    price: str = ""                # 요금(원문 그대로)
    booking: str = ""              # 이 프로그램만의 예약 조건
    contact: str = ""              # 이 프로그램만의 문의 전화


class ExperienceAmenities(BaseModel):
    facilities: list[str] = []
    kids: str = ""
    sameDay: str = ""
    accessible: str = ""
    language: str = ""


class ExperiencePlace(BaseModel):
    slug: str
    name: str
    area: str = ""
    kinds: list[str] = []
    intro: str = ""
    address: str = ""
    contact: str = ""
    booking: str = ""
    homepage: str = ""
    instagram: str = ""
    source: str = ""
    checked: str = ""              # 원문을 확인한 날(YYYY-MM-DD)
    photo: ExperiencePhoto | None = None
    programs: list[ExperienceProgram] = []
    amenities: ExperienceAmenities | None = None


class ExperienceList(BaseModel):
    items: list[ExperiencePlace]
    total: int
    checked: str                   # 가장 최근에 확인한 날(화면 위 "확인한 날")


_URL = r"^$|^https?://\S+$"
_PHONE = r"^[0-9+\-() ]*$"


class ExperienceProgramInput(BaseModel):
    title: str = Field(min_length=1, max_length=60, pattern=r"\S")
    what: str = Field(default="", max_length=500)
    duration: str = Field(default="", max_length=60)
    price: str = Field(default="", max_length=100)
    booking: str = Field(default="", max_length=200)
    contact: str = Field(default="", max_length=30, pattern=_PHONE)

    @field_validator("title", "what", "duration", "price", "booking", "contact")
    @classmethod
    def strip(cls, value: str) -> str:
        return value.strip()


class ExperienceInput(BaseModel):
    """관리자가 고치는 체험하는 곳. 사진 · 편의 정보는 출처가 있는 자료라 화면에서 고치지 않고 그대로 둡니다."""

    name: str = Field(min_length=1, max_length=60, pattern=r"\S")
    area: str = Field(default="", max_length=60)
    kinds: list[str] = Field(default=[], max_length=10)
    intro: str = Field(default="", max_length=500)
    address: str = Field(default="", max_length=200)
    contact: str = Field(default="", max_length=30, pattern=_PHONE)
    booking: str = Field(default="", max_length=300)
    homepage: str = Field(default="", max_length=300, pattern=_URL)
    instagram: str = Field(default="", max_length=300, pattern=_URL)
    source: str = Field(default="", max_length=300, pattern=_URL)
    checked: str = Field(default="", pattern=r"^$|^\d{4}-\d{2}-\d{2}$")
    programs: list[ExperienceProgramInput] = Field(min_length=1, max_length=20)

    @field_validator("name", "area", "intro", "address", "contact", "booking", "homepage", "instagram", "source", "checked")
    @classmethod
    def strip(cls, value: str) -> str:
        return value.strip()

    @field_validator("kinds")
    @classmethod
    def clean_kinds(cls, kinds: list[str]) -> list[str]:
        cleaned = [k.strip() for k in kinds if k.strip()]
        if any(len(k) > 30 for k in cleaned):
            raise ValueError("꼬리표 하나는 30자까지입니다.")
        return cleaned


class ExperienceCreate(ExperienceInput):
    # 주소(/visit/slug)가 되므로 넣을 때만 정하고, 고칠 때는 바꾸지 않습니다(이미 퍼진 링크가 깨지지 않게).
    slug: str = Field(pattern=r"^[a-z0-9][a-z0-9-]{1,39}$")


class AdminExperience(ExperiencePlace):
    hidden: bool = False


class AdminExperienceList(BaseModel):
    items: list[AdminExperience]
    total: int
    next_cursor: str | None = None


# ---------- 관리자 AI 명령 (POST /admin/ai/plan · /admin/ai/apply) ----------
AdminAiOp = Literal["sool_create", "sool_update", "sool_hide", "sool_restore", "place_create", "place_update", "place_hide", "place_restore"]


class AdminAiAction(BaseModel):
    """AI 가 짠 한 가지 일. fields 는 바꿀(넣을) 칸만 — 고칠 때는 나머지를 지금 값에서 가져옵니다."""

    op: AdminAiOp
    target: str = Field(default="", max_length=60)   # 술 id · 체험 slug(체험 넣기도 새 slug)
    label: str = Field(default="", max_length=200)   # 화면에 보일 한 줄 설명
    fields: dict = {}
    error: str = ""                                  # 지금 할 수 없는 까닭(있으면 반영하지 않음)


class AdminAiRequest(BaseModel):
    message: str = Field(min_length=1, max_length=2000, pattern=r"\S")


class AdminAiPlan(BaseModel):
    reply: str
    actions: list[AdminAiAction]


class AdminAiApplyRequest(BaseModel):
    actions: list[AdminAiAction] = Field(max_length=20)


class AdminAiResult(BaseModel):
    label: str
    ok: bool
    detail: str = ""


class AdminAiApplied(BaseModel):
    results: list[AdminAiResult]
