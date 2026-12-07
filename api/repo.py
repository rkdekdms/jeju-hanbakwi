"""DB(Supabase)에 묻고 답을 받아 오는 곳. (저장소 패턴)

서버의 다른 파일은 DB 를 직접 만지지 않고 여기 있는 함수만 부릅니다.
=> DB 가 바뀌어도 이 파일만 고치면 되고, 테스트에서는 가짜(tests/fakes.py)로 바꿔 끼울 수 있습니다.

다른 파일이 기대하는 함수는 아래가 전부입니다. 가짜 DB 도 이 이름과 모양만 맞추면 됩니다.
  list_spots(page, size) → (목록, 전체 개수)
  get_spot(spot_id) → 한 곳 또는 None
  list_sools(group) → 보이는 술 목록 (group 이 None 이면 전부)
  get_sool(sool_id) → 보이는 술 하나 또는 None
  list_all_sools(group) · get_sool_any(sool_id) → 숨긴 술까지 (관리자)
  create_sool(sool) → 넣은 술 / update_sool(sool_id, fields) → 바뀐 술 또는 None (관리자)
  list_experiences() → 체험하는 곳 전부(숨긴 곳 포함, 순서대로) / get_experience(slug) → 한 곳 또는 None
  create_experience(place) → 넣은 곳 / update_experience(slug, fields) → 바뀐 곳 또는 None (관리자)
  get_ai_usage(subject) → 그 대상이 AI 추천을 받은 횟수(없으면 0)
  add_ai_usage(subject) → 횟수 1 늘리기
"""

from functools import lru_cache

from supabase import Client, create_client

from config import settings


@lru_cache
def get_client() -> Client:
    """Supabase 연결은 한 번만 만들어 계속 씁니다."""
    if not settings.supabase_url or not settings.supabase_service_role_key:
        raise RuntimeError("api/.env 에 SUPABASE_URL 과 SUPABASE_SERVICE_ROLE_KEY 를 넣어 주세요.")
    return create_client(settings.supabase_url, settings.supabase_service_role_key)


class SupabaseRepo:
    def __init__(self, client: Client):
        self.db = client

    # ---------- 관광지 ----------
    def list_spots(self, page=1, size=20):
        """관광지를 id 순서로 쪽을 나눠 돌려줍니다. → (목록, 전체 개수)"""
        query = self.db.table("spots").select("*", count="exact")
        start = (page - 1) * size
        result = query.order("id").range(start, start + size - 1).execute()
        return result.data, result.count or 0

    def get_spot(self, spot_id: int):
        result = self.db.table("spots").select("*").eq("id", spot_id).limit(1).execute()
        return result.data[0] if result.data else None

    # ---------- 제주의 술 (내 과제) ----------
    # "*" 로 읽습니다: 006 의 hidden · phone 칸이 아직 없는 DB 에서도 그대로 돌게 하려고(없으면 그 칸만 빠짐).
    def list_sools(self, group: str | None = None):
        """보이는 술을 화면 순서(sort_order)대로 돌려줍니다. group 은 주종의 앞글자로 찾습니다("탁주" → 탁주(고도)·탁주(저도))."""
        return [s for s in self.list_all_sools(group) if not s.get("hidden")]

    def get_sool(self, sool_id: str):
        """보이는 술 하나. 숨긴 술은 없는 것처럼 None."""
        sool = self.get_sool_any(sool_id)
        return None if sool is None or sool.get("hidden") else sool

    # ---------- 관리자: 숨긴 술까지 (supabase/migrations/006_sool_admin.sql) ----------
    def list_all_sools(self, group: str | None = None):
        query = self.db.table("sools").select("*")
        if group:
            query = query.like("kind", f"{group}%")
        return query.order("sort_order").execute().data

    def get_sool_any(self, sool_id: str):
        result = self.db.table("sools").select("*").eq("id", sool_id).limit(1).execute()
        return result.data[0] if result.data else None

    def create_sool(self, sool: dict) -> dict:
        """새 술을 맨 뒤 순서로 넣고, 넣은 줄을 돌려줍니다. id 는 부르는 쪽(services/sool_admin.py)이 정합니다."""
        last = self.db.table("sools").select("sort_order").order("sort_order", desc=True).limit(1).execute().data
        row = {**sool, "sort_order": (last[0]["sort_order"] + 1) if last else 1}
        return self.db.table("sools").insert(row).execute().data[0]

    def update_sool(self, sool_id: str, fields: dict):
        """바꿀 칸만 덮어씁니다(숨기기도 {"hidden": True}). 없는 id 면 None."""
        result = self.db.table("sools").update({**fields, "updated_at": "now()"}).eq("id", sool_id).execute()
        return result.data[0] if result.data else None

    # ---------- 경험하기 체험 (supabase/migrations/007_experiences.sql) ----------
    # 숨긴 곳도 함께 돌려주고, 거르기는 services/experiences.py 가 합니다(곳이 몇 개뿐이라).
    def list_experiences(self):
        return self.db.table("experience_places").select("*").order("sort_order").execute().data

    def get_experience(self, slug: str):
        result = self.db.table("experience_places").select("*").eq("slug", slug).limit(1).execute()
        return result.data[0] if result.data else None

    def create_experience(self, place: dict) -> dict:
        """새 곳을 맨 뒤 순서로 넣습니다. slug 가 겹치면 DB 가 막습니다(부르는 쪽이 먼저 확인)."""
        last = self.db.table("experience_places").select("sort_order").order("sort_order", desc=True).limit(1).execute().data
        row = {**place, "sort_order": (last[0]["sort_order"] + 1) if last else 1}
        return self.db.table("experience_places").insert(row).execute().data[0]

    def update_experience(self, slug: str, fields: dict):
        result = self.db.table("experience_places").update({**fields, "updated_at": "now()"}).eq("slug", slug).execute()
        return result.data[0] if result.data else None

    # ---------- AI 사용 횟수 (supabase/migrations/005_ai_usage.sql) ----------
    def get_ai_usage(self, subject: str) -> int:
        result = self.db.table("ai_usage").select("used").eq("subject", subject).limit(1).execute()
        return result.data[0]["used"] if result.data else 0

    def add_ai_usage(self, subject: str) -> None:
        # 읽고 1 더해 덮어씁니다. 동시에 두 번 오면 한 번만 셀 수 있지만, 무료 3번을 세는 데는 충분합니다.
        used = self.get_ai_usage(subject) + 1
        self.db.table("ai_usage").upsert({"subject": subject, "used": used, "updated_at": "now()"}).execute()


def get_repo() -> SupabaseRepo:
    return SupabaseRepo(get_client())
