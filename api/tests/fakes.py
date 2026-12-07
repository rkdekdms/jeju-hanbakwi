"""테스트용 가짜 DB. repo.SupabaseRepo 와 같은 함수를 메모리 안에서 흉내 냅니다."""


def make_spot(spot_id: int, title: str, category: str, area: str, theme_tags: list[str], indoor: bool) -> dict:
    """필드는 schemas.Spot 과 같습니다."""
    return {
        "id": spot_id,
        "title": title,
        "category": category,
        "area": area,
        "address": f"제주특별자치도 {title}",
        "lat": 33.4,
        "lng": 126.5,
        "image_url": None,
        "image_credit": None,
        "image_source_url": None,
        "overview": f"{title} 소개 글입니다.",
        "one_liner": f"{title} 한 줄 소개입니다.",
        "theme_tags": theme_tags,
        "indoor": indoor,
    }


# 테스트 안에 직접 적은 관광지 12건
SPOTS = [
    make_spot(1, "성산일출봉", "관광지", "동부", ["바다", "오름", "사진"], False),
    make_spot(2, "만장굴", "관광지", "동부", [], True),
    make_spot(3, "협재해수욕장", "관광지", "서부", ["바다", "아이와"], False),
    make_spot(4, "천지연폭포", "관광지", "서귀포시", ["숲", "폭포"], False),
    make_spot(5, "오설록 티뮤지엄", "문화시설", "서부", ["박물관", "카페"], True),
    make_spot(6, "아쿠아플라넷 제주", "문화시설", "동부", ["아이와"], True),
    make_spot(7, "국립제주박물관", "문화시설", "제주시", ["박물관", "체험", "역사", "아이와"], True),
    make_spot(8, "사려니숲길", "관광지", "동부", ["숲"], False),
    make_spot(9, "새별오름", "관광지", "서부", ["오름"], False),
    make_spot(10, "카멜리아힐", "관광지", "서부", ["사진"], False),
    make_spot(11, "동문재래시장", "쇼핑", "제주시", ["시장"], False),
    make_spot(12, "흑돼지거리", "음식점", "제주시", [], False),
]


def make_sool(sool_id: str, name: str, kind: str, abv: float | None, volume_ml: int | None, feature: str = "") -> dict:
    """필드는 schemas.Sool 과 같습니다."""
    return {
        "id": sool_id,
        "name": name,
        "kind": kind,
        "abv": abv,
        "volume_ml": volume_ml,
        "intro": f"{name} 소개 글입니다.",
        "feature": feature,
        "brewery": "테스트 양조장",
        "address": "제주 제주시",
        "homepage": "",
        "awards": [],
        "lat": 33.5,
        "lng": 126.5,
        "location_precision": "동네",
        "image_url": None,
        "image_source_url": None,
    }


# 테스트 안에 직접 적은 술 5건 (갈래마다 하나 이상, 탁주는 고도·저도 둘)
SOOLS = [
    make_sool("takju-high", "탁주 고도", "탁주(고도)", 12, 330),
    make_sool("takju-low", "탁주 저도", "탁주(저도)", 6, 750),
    make_sool("omegi", "오메기술", "약주", 13, 375, "갈치조림, 흑돼지주물럭과 잘 어울린다."),
    make_sool("gosori", "고소리술", "증류주", 40, None, "방어회, 전복 등 해산물"),
    make_sool("gyul-wine", "감귤 과실주", "과실주", None, None, "삼겹살, 치즈"),
]


class FakeRepo:
    def __init__(self):
        self.spots = [dict(spot) for spot in SPOTS]
        self.sools = [{**sool, "sort_order": i + 1} for i, sool in enumerate(SOOLS)]
        self.ai_usage: dict[str, int] = {}

    def list_spots(self, page=1, size=20):
        start = (page - 1) * size
        return self.spots[start : start + size], len(self.spots)

    def get_spot(self, spot_id):
        return next((s for s in self.spots if s["id"] == spot_id), None)

    def list_sools(self, group=None):
        return [s for s in self.list_all_sools(group) if not s.get("hidden")]

    def get_sool(self, sool_id):
        sool = self.get_sool_any(sool_id)
        return None if sool is None or sool.get("hidden") else sool

    # 관리자 (repo.SupabaseRepo 와 같은 이름 · 모양)
    def list_all_sools(self, group=None):
        if group is None:
            return self.sools
        return [s for s in self.sools if s["kind"].startswith(group)]

    def get_sool_any(self, sool_id):
        return next((s for s in self.sools if s["id"] == sool_id), None)

    def create_sool(self, sool):
        order = max((s.get("sort_order", 0) for s in self.sools), default=0) + 1
        row = {"hidden": False, "image_url": None, "image_source_url": None, "location_precision": "", "sort_order": order, **sool}
        self.sools.append(row)
        return row

    def update_sool(self, sool_id, fields):
        sool = self.get_sool_any(sool_id)
        if sool is None:
            return None
        sool.update(fields)
        return sool

    # 경험하기 체험. experiences_ready = False 면 007 을 안 돌린 DB 처럼 "표가 없다"는 오류를 냅니다.
    experiences_ready = True

    def _experience_rows(self):
        if not self.experiences_ready:
            raise RuntimeError("Could not find the table 'public.experience_places' in the schema cache")
        if not hasattr(self, "experiences"):
            from services.experiences import seed_places

            self.experiences = [{**p, "hidden": False, "sort_order": i + 1} for i, p in enumerate(seed_places())]
        return self.experiences

    def list_experiences(self):
        return self._experience_rows()

    def get_experience(self, slug):
        return next((p for p in self._experience_rows() if p["slug"] == slug), None)

    def create_experience(self, place):
        rows = self._experience_rows()
        place = {**place, "sort_order": max((p["sort_order"] for p in rows), default=0) + 1}
        rows.append(place)
        return place

    def update_experience(self, slug, fields):
        place = self.get_experience(slug)
        if place is None:
            return None
        place.update(fields)
        return place

    def get_ai_usage(self, subject):
        return self.ai_usage.get(subject, 0)

    def add_ai_usage(self, subject):
        self.ai_usage[subject] = self.ai_usage.get(subject, 0) + 1
