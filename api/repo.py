"""DB(Supabase)에 묻고 답을 받아 오는 곳. (저장소 패턴)

서버의 다른 파일은 DB 를 직접 만지지 않고 여기 있는 함수만 부릅니다.
=> DB 가 바뀌어도 이 파일만 고치면 되고, 테스트에서는 가짜(tests/fakes.py)로 바꿔 끼울 수 있습니다.

다른 파일이 기대하는 함수는 아래가 전부입니다. 가짜 DB 도 이 이름과 모양만 맞추면 됩니다.
  list_spots(page, size) → (목록, 전체 개수)
  get_spot(spot_id) → 한 곳 또는 None
  list_sools(group) → 술 목록 (group 이 None 이면 전부)
  get_sool(sool_id) → 술 하나 또는 None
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
    SOOL_COLUMNS = (
        "id,name,kind,abv,volume_ml,intro,feature,brewery,address,homepage,awards,"
        "lat,lng,location_precision,image_url,image_source_url"
    )

    def list_sools(self, group: str | None = None):
        """술을 화면 순서(sort_order)대로 돌려줍니다. group 은 주종의 앞글자로 찾습니다("탁주" → 탁주(고도)·탁주(저도))."""
        query = self.db.table("sools").select(self.SOOL_COLUMNS)
        if group:
            query = query.like("kind", f"{group}%")
        return query.order("sort_order").execute().data

    def get_sool(self, sool_id: str):
        result = self.db.table("sools").select(self.SOOL_COLUMNS).eq("id", sool_id).limit(1).execute()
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
