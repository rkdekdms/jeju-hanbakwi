"""관리자 AI 명령: "이 술 넣어 줘 · 정리해 줘" 같은 말을 Gemini 가 일(액션) 목록으로 바꿉니다.

안전 장치(왜 이렇게 두 단계인가):
1. plan: AI 가 짠 일을 *보여 주기만* 합니다(DB 를 바꾸지 않음). 지어낸 id · 규칙에 맞지 않는 값은 error 로 표시해 막습니다.
2. apply: 관리자가 확인 단추를 누르면, 같은 검사를 서버에서 다시 한 뒤 반영합니다(화면이 보낸 값을 믿지 않음).
지우기는 없고 '숨기기'만 있어 언제든 되살릴 수 있습니다. 고치기는 AI 가 말한 칸만 바꾸고 나머지는 지금 값을 지킵니다.
"""

from pydantic import ValidationError

from config import settings
from schemas import ExperienceCreate, ExperienceInput, SoolInput
from services import experiences, gemini, sool_admin

AI_TIMEOUT = 30
MAX_ACTIONS = 10

OPS = ("sool_create", "sool_update", "sool_hide", "sool_restore", "place_create", "place_update", "place_hide", "place_restore")
SOOL_FIELDS = tuple(SoolInput.model_fields)
PLACE_FIELDS = tuple(ExperienceCreate.model_fields)

_STR = {"type": "STRING"}
_NUM = {"type": "NUMBER"}
_STRS = {"type": "ARRAY", "items": _STR}
_SOOL = {
    "type": "OBJECT",
    "properties": {
        "name": _STR, "kind": _STR, "abv": _NUM, "volume_ml": _NUM, "intro": _STR, "feature": _STR, "brewery": _STR,
        "address": _STR, "homepage": _STR, "phone": _STR, "awards": _STRS, "lat": _NUM, "lng": _NUM,
    },
}
_PLACE = {
    "type": "OBJECT",
    "properties": {
        "slug": _STR, "name": _STR, "area": _STR, "kinds": _STRS, "intro": _STR, "address": _STR, "contact": _STR,
        "booking": _STR, "homepage": _STR, "instagram": _STR, "source": _STR, "checked": _STR,
        "programs": {
            "type": "ARRAY",
            "items": {"type": "OBJECT", "properties": {"title": _STR, "what": _STR, "duration": _STR, "price": _STR, "booking": _STR, "contact": _STR}},
        },
    },
}
# 일 종류마다 따로 목록을 두고 칸을 required 로 강제합니다. 한 덩어리 목록 + 선택 칸으로 두면 작은 모델이 칸을 통째로 빼먹음.
# (술 고치기도 그 술의 전체 값을 받아, 서버가 지금 값과 비교해 바뀐 칸만 가려냅니다.)
_NEW_SOOL = {**_SOOL, "required": ["name", "kind", "brewery"]}
_NEW_PLACE = {**_PLACE, "required": ["slug", "name", "programs"]}
# 고치기에서 바꿀 수 있는 칸(값은 글로 받고 서버가 숫자 · 목록으로 바꿈). 체험의 프로그램은 화면에서 고치게 둡니다.
SOOL_CHANGE_FIELDS = tuple(SoolInput.model_fields)
PLACE_CHANGE_FIELDS = tuple(f for f in ExperienceInput.model_fields if f != "programs")
NUMBER_FIELDS = {"abv": float, "volume_ml": int, "lat": float, "lng": float}
LIST_FIELDS = {"awards": chr(10), "kinds": ","}
# 목록 이름 → (일 종류, 칸 틀 또는 None)
LISTS = {
    "sool_creates": ("sool_create", ("sool", _NEW_SOOL)),
    "sool_updates": ("sool_update", None),
    "sool_hides": ("sool_hide", None),
    "sool_restores": ("sool_restore", None),
    "place_creates": ("place_create", ("place", _NEW_PLACE)),
    "place_updates": ("place_update", None),
    "place_hides": ("place_hide", None),
    "place_restores": ("place_restore", None),
}


def _schema_for(repo) -> dict:
    """일 종류별 목록 틀. target 은 실제 있는 술 id · 체험 slug 로만 고르게 합니다(글로 두면 엉뚱한 긴 글을 쏟아냄)."""
    sool_ids = [s["id"] for s in repo.list_all_sools(None)]
    place_slugs = [p["slug"] for p in experiences.all_places(repo)]
    props: dict = {"reply": _STR}
    for name, (op, body) in LISTS.items():
        item_props: dict = {"label": _STR}
        required = ["label"]
        if not op.endswith("_create"):
            item_props["target"] = {"type": "STRING", "enum": sool_ids if op.startswith("sool_") else place_slugs}
            required.insert(0, "target")
        if body:
            item_props[body[0]] = body[1]
            required.append(body[0])
        if op.endswith("_update"):
            # 바꿀 칸을 {칸, 값} 쌍으로 꼭 1개 이상 받습니다(전체 값을 받으면 작은 모델이 소개 같은 칸을 빼먹음).
            fields = SOOL_CHANGE_FIELDS if op.startswith("sool_") else PLACE_CHANGE_FIELDS
            change = {"type": "OBJECT", "properties": {"field": {"type": "STRING", "enum": list(fields)}, "value": _STR}, "required": ["field", "value"]}
            item_props["changes"] = {"type": "ARRAY", "items": change, "minItems": 1}
            required.append("changes")
        props[name] = {"type": "ARRAY", "items": {"type": "OBJECT", "properties": item_props, "required": required}}
    return {"type": "OBJECT", "properties": props, "required": ["reply"]}


RULES = """너는 제주 전통주 안내 서비스의 관리자 도우미야. 관리자의 말을 읽고, 아래 '지금 자료'를 바탕으로 할 일을 종류별 목록에 담아.
- 목록: sool_creates(술 넣기) · sool_updates(술 고치기) · sool_hides / sool_restores(술 숨기기 / 되살리기), place_creates · place_updates · place_hides · place_restores(경험하기 체험, 같은 뜻). 할 일이 없는 목록은 비워 둬.
- target 은 반드시 '지금 자료'에 있는 술 id 또는 체험 slug. 어느 것인지 확실하지 않으면 아무 목록에도 넣지 말고 reply 로 되물어.
- sool_creates 의 sool: name, kind(탁주(고도)·탁주(저도)·약주·증류주·과실주·리큐르 처럼 앞 글자가 갈래), brewery 필수. 관리자가 말한 값(도수 · 용량 · 주소 · 전화 …)은 빠뜨리지 말고 옮겨. 숫자는 숫자로(6% → abv 6, 750ml → volume_ml 750). 모르는 값은 쓰지 말고, 사실을 지어내지 마.
  예) "한라 생막걸리(탁주 저도, 6%, 750ml, 한라양조) 넣어 줘" → sool {name "한라 생막걸리", kind "탁주(저도)", abv 6, volume_ml 750, brewery "한라양조"}.
- sool_updates / place_updates 의 changes: 바꿀 칸만 {field, value} 로(예: 소개를 고치면 field intro, value 새 소개 글 전체). 숫자는 "13" 처럼 글로, awards 는 줄바꿈으로, 체험 kinds 는 쉼표로 이어서. 안 바꾸는 칸은 쓰지 마.
- '정리해 줘'는 문구 다듬기(띄어쓰기·맞춤법·중복 제거·소개 문장 정돈), 표기 통일, 틀린 칸 바로잡기야. 사실은 바꾸거나 지어내지 마. 범위를 말하면(예: 증류주 전부) 해당하는 모든 술을 sool_updates 에.
- place_creates 의 place: slug(영문 소문자·숫자·하이픈 2~40자), name, programs(1개 이상, 각각 title) 필수.
- 지우는 기능은 없어. 지워 달라고 하면 hides 에 넣고 reply 에 '숨기기'라고 알려.
- 아직 반영 전이야. reply 는 "이렇게 하려고 해요"처럼 계획으로, 한두 문장 쉬운 말로. label 은 관리자가 읽을 한 줄 설명(예: "고소리술 소개 다듬기"). 한 번에 최대 10개.
"""


def _brief(repo) -> str:
    """AI 에게 줄 지금 자료. 문구를 정리하려면 현재 글을 알아야 해서 소개 · 특징도 통째로 줍니다(40개에 약 8천 자)."""
    sools = []
    for s in repo.list_all_sools(None):
        head = f"{s['id']} | {s['name']} | {s['kind']} | {s.get('brewery', '')} | {s.get('abv')}% | {s.get('volume_ml')}ml{' | 숨김' if s.get('hidden') else ''}"
        sools.append(f"{head}\n  소개: {s.get('intro') or ''}\n  특징: {s.get('feature') or ''}")
    places = [f"{p['slug']} | {p['name']}{' | 숨김' if p.get('hidden') else ''}" for p in experiences.all_places(repo)]
    return "[술: id | 이름 | 갈래 | 양조장 | 도수 | 용량]\n" + "\n".join(sools) + "\n\n[체험: slug | 이름]\n" + "\n".join(places)


def _clean(raw: dict, allowed: tuple[str, ...]) -> dict:
    """AI 가 준 칸 중 허용된 것만, 값이 있는 것만. 정수여야 하는 칸은 정수로."""
    out = {k: v for k, v in raw.items() if k in allowed and v is not None}
    if isinstance(out.get("volume_ml"), float):
        out["volume_ml"] = int(out["volume_ml"])
    return out


def _check(op: str, target: str, fields: dict, repo) -> tuple[dict, str]:
    """일 하나를 검사해 (합친 칸, 오류 글). 오류가 비어 있으면 반영해도 되는 일입니다."""
    try:
        if op.startswith("sool_"):
            if op == "sool_create":
                return SoolInput(**fields).model_dump(), ""
            current = next((s for s in repo.list_all_sools(None) if s["id"] == target), None)
            if current is None:
                return {}, "없는 술입니다."
            if op in ("sool_hide", "sool_restore"):
                return {}, ""
            merged = {k: current.get(k) for k in SOOL_FIELDS} | fields
            merged["awards"] = merged.get("awards") or []
            merged["phone"] = merged.get("phone") or ""
            return SoolInput(**{k: v for k, v in merged.items() if v is not None}).model_dump(), ""
        current = next((p for p in experiences.all_places(repo) if p["slug"] == target), None)
        if op == "place_create":
            if current is not None:
                return {}, "이미 쓰는 주소(slug)입니다."
            return ExperienceCreate(**{**fields, "slug": target}).model_dump(), ""
        if current is None:
            return {}, "없는 체험하는 곳입니다."
        if op in ("place_hide", "place_restore"):
            return {}, ""
        merged = {k: current.get(k) for k in ExperienceInput.model_fields} | fields
        return ExperienceInput(**{k: v for k, v in merged.items() if v is not None}).model_dump(), ""
    except ValidationError as error:
        first = error.errors()[0]
        return {}, f"{'.'.join(str(p) for p in first['loc'])}: {first['msg']}"


def _from_changes(changes: list[dict], allowed: tuple[str, ...]) -> dict:
    """[{field, value}] → {칸: 값}. 값은 글이라, 숫자칸은 숫자로 · 목록칸은 줄(또는 쉼표)로 나눠 바꿉니다. 못 바꾸는 값은 버립니다."""
    out: dict = {}
    for change in changes:
        field, value = change.get("field"), str(change.get("value") or "").strip()
        if field not in allowed:
            continue
        try:
            if field in NUMBER_FIELDS:
                out[field] = NUMBER_FIELDS[field](float(value)) if value else None
            elif field in LIST_FIELDS:
                out[field] = [v.strip() for v in value.split(LIST_FIELDS[field]) if v.strip()]
            else:
                out[field] = value
        except ValueError:
            continue
    return {k: v for k, v in out.items() if v is not None}


def plan(repo, message: str) -> dict:
    """말 → 일 목록. AI 를 못 쓰면 gemini.AiError 가 그대로 올라갑니다(라우터가 503 으로 바꿈)."""
    prompt = f"{RULES}\n[지금 자료]\n{_brief(repo)}\n\n[관리자의 말]\n{message}"
    answer = gemini.ask_json(prompt, _schema_for(repo), timeout=AI_TIMEOUT, model=settings.admin_ai_model)
    actions = []
    for name, (op, body) in LISTS.items():
        for raw in answer.get(name) or []:
            if len(actions) >= MAX_ACTIONS:
                break
            target = str(raw.get("target") or "").strip()
            fields: dict = {}
            if body:
                fields = _clean(raw.get(body[0]) or {}, SOOL_FIELDS if body[0] == "sool" else PLACE_FIELDS)
            if op.endswith("_update"):
                allowed = SOOL_CHANGE_FIELDS if op == "sool_update" else PLACE_CHANGE_FIELDS
                fields = _from_changes(raw.get("changes") or [], allowed)
            if op == "place_create":
                target = str(fields.get("slug") or "").strip()
            fields.pop("slug", None)
            _, error = _check(op, target, fields, repo)
            if op.endswith("_update") and not fields and not error:
                error = "바꿀 내용이 없어요."
            actions.append({"op": op, "target": target, "label": str(raw.get("label") or op)[:200], "fields": fields, "error": error})
    return {"reply": str(answer.get("reply") or "")[:1000], "actions": actions}


def apply(repo, actions: list[dict]) -> list[dict]:
    """관리자가 확인한 일을 하나씩 반영. 하나가 실패해도 나머지는 계속하고, 결과를 모두 돌려줍니다."""
    results = []
    for a in actions:
        op, target, label = a["op"], a["target"], a["label"] or a["op"]
        merged, error = _check(op, target, a["fields"], repo)
        if error:
            results.append({"label": label, "ok": False, "detail": error})
            continue
        try:
            if op == "sool_create":
                sool_admin.create(repo, merged)
            elif op == "sool_update":
                sool_admin.update(repo, target, merged)
            elif op.startswith("sool_"):
                sool_admin.set_hidden(repo, target, op == "sool_hide")
            elif op == "place_create":
                experiences.create(repo, merged)
            elif op == "place_update":
                experiences.update(repo, target, merged)
            else:
                experiences.set_hidden(repo, target, op == "place_hide")
            results.append({"label": label, "ok": True, "detail": ""})
        except (sool_admin.SoolNotFound, experiences.PlaceNotFound):
            results.append({"label": label, "ok": False, "detail": "없는 항목입니다."})
        except (sool_admin.DbNotReady, experiences.DbNotReady):
            results.append({"label": label, "ok": False, "detail": "DB 준비가 안 됐습니다."})
        except experiences.SlugTaken:
            results.append({"label": label, "ok": False, "detail": "이미 쓰는 주소(slug)입니다."})
    return results
