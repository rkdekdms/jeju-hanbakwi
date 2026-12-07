# API 명세 — 제주 한 바퀴

웹(Next.js)과 앱(Flutter)이 함께 쓰는 약속입니다. 서버(FastAPI)는 이 문서대로 응답합니다.

- 로컬 주소: `http://localhost:8000` (안드로이드 에뮬레이터에서는 `http://10.0.2.2:8000`)
- 직접 눌러 보기: `http://localhost:8000/docs`
- 모든 응답은 JSON, 오류는 `{ "detail": "설명" }`
- 로그인이 필요한 주소는 `Authorization: Bearer <Supabase 액세스 토큰>` 헤더가 있어야 하고, 없거나 틀리면 `401`

## 자료 모양

### Spot (관광지)

```json
{
  "id": 1,
  "title": "성산일출봉",
  "category": "관광지",
  "area": "동부",
  "address": "제주특별자치도 서귀포시 성산읍 일출로 284-12",
  "lat": 33.4581,
  "lng": 126.9426,
  "image_url": null,
  "image_credit": null,
  "image_source_url": null,
  "overview": "긴 소개 글",
  "one_liner": "한 줄 소개",
  "theme_tags": ["오름", "바다", "사진"],
  "indoor": false
}
```

- `image_url` 은 `null` 일 수 있습니다(화면은 대체 그림을 보여 줍니다). 값이 있으면 항상 `http` 로 시작하는 완성된 주소입니다. 우리 서버에 있는 사진은 요청이 들어온 서버 주소가 앞에 붙어 옵니다(예: `http://localhost:8000/photos/S001.jpg`, 에뮬레이터에서는 `http://10.0.2.2:8000/photos/S001.jpg`).
- `image_credit` 은 사진의 저작자와 라이선스입니다(예: `"홍길동 · CC BY-SA 4.0"`). 값이 있으면 **상세 화면의 사진 아래에 반드시 보여 줍니다.** `image_source_url` 이 있으면 그 글자를 원본 쪽으로 가는 링크로 만듭니다. 둘 다 `null` 일 수 있습니다.
- `category`: 관광지 · 문화시설 · 축제 · 레포츠 · 쇼핑 · 음식점
- `area`: 제주시 · 서귀포시 · 동부 · 서부

### Sool (제주의 술 — 내 과제 탐라아라길)

공공데이터 「한국농수산식품유통공사_전통주정보」에서 고른 제주 양조장의 술입니다. 글은 원본 그대로입니다.

```json
{
  "id": "jeju-002",
  "name": "귀감",
  "kind": "증류주",
  "abv": 25,
  "volume_ml": 350,
  "intro": "제품 소개 글",
  "feature": "특징 · 어울리는 음식",
  "brewery": "시트러스",
  "address": "제주특별자치도 서귀포시 남원읍 신례천로46",
  "homepage": "https://…",
  "phone": "064-767-9800",
  "awards": ["2023 몽드셀렉션 금상"],
  "lat": 33.299411,
  "lng": 126.625653,
  "location_precision": "동네",
  "image_url": "/images/products/jeju-002.png",
  "image_source_url": "https://thesool.com/front/find/M000000082/view.do?productId=PR00000503"
}
```

- `id` 는 주소에 쓰는 글자입니다(`jeju-001` ~ `jeju-040`, CSV 의 번호).
- `kind` 는 원본 주종 그대로입니다: 탁주(고도) · 탁주(저도) · 약주 · 증류주 · 과실주 · 리큐르
- `abv`(도수 %), `volume_ml`(용량)은 원본에 없으면 `null`. `intro` · `feature` · `homepage` · `phone` 은 없으면 `""`.
- `phone` 은 양조장 문의 전화입니다(더술닷컴 상품 쪽의 "문의", `02-1234-5678` 처럼 줄표를 넣은 모양). DB 칸이 아니라 서버 파일 `api/data/sool_phones.json` 에서 붙입니다(CSV 의 `문의전화` 로 `api/tools/make_sool_seed.py` 가 만듦). 화면은 이것으로 전화 걸기 버튼을 만듭니다.
- `lat` · `lng` 는 양조장 주소를 OpenStreetMap 으로 바꾼 좌표입니다(못 찾으면 `null`). `location_precision` 은 `"건물"`(그 건물) · `"도로"` · `"동네"`(마을 · 길 수준의 대략 위치) · `""`(없음). 지도에는 "대략 위치"라고 함께 보여 줍니다.
- `image_url` 은 **웹이 가진 상품 사진의 경로**입니다(`web/public/images/products/`). 저작권 때문에 사진 파일은 git 에 없고 각자 PC 에 받아 둡니다(`api/tools/fetch_product_photos.py`). 파일이 없으면 화면은 갈래 사진으로 대신합니다. `null` 일 수 있습니다.
- `image_source_url` 은 사진 출처(더술닷컴 상품 쪽). 사진을 보여 줄 때 출처 링크로 함께 보여 줍니다. `null` 일 수 있습니다.

### Itinerary (일정)

```json
[
  {
    "day": 1,
    "date": "2026-12-01",
    "weather": "비",
    "items": [
      { "time": "오전", "spot_id": 12, "title": "아쿠아플라넷 제주", "reason": "비가 와도 즐길 수 있는 실내 코스" }
    ]
  }
]
```

- `time`: 오전 · 점심 · 오후 · 저녁
- `date`, `weather` 는 `null` 일 수 있습니다.

## 주소 목록

| 방법 | 주소 | 로그인 | 설명 |
|---|---|---|---|
| GET | `/health` | - | `{ "status": "ok" }` |
| GET | `/status` | - | 무엇이 연결됐는지 (운영 확인용) |
| GET | `/meta` | - | 화면에서 쓰는 선택지 |
| GET | `/spots` | - | 관광지 목록 |
| GET | `/spots/{id}` | - | 관광지 한 곳 (없으면 404) |
| GET | `/sools` | - | 제주의 술 목록 (내 과제) |
| GET | `/sools/pairing?food=` | - | 음식에 어울리는 술 추천 |
| GET | `/sools/gift?wish=` | 없음 | 선물 고르기(받는 사람 · 예산 · 취향 글 → 선물하기 좋은 술 3가지, 음식 추천과 같은 응답 · 무료 횟수) |
| GET | `/sools/taste?strength=&taste=&scent=` | - | 취향(도수 · 맛 · 재료)으로 술 추천 |
| POST | `/sools/chat` | - | 술 안내 챗봇 |
| GET | `/sools/{id}` | - | 술 하나 (없으면 404) |
| GET | `/experiences` | - | 경험하기: 술 빚기 · 증류 체험을 하는 곳 목록 |
| GET | `/experiences/{slug}` | - | 체험하는 곳 하나 (없거나 숨겼으면 404) |
| GET | `/admin/check` | 관리자 | 관리자 비밀번호 확인 |
| GET | `/admin/sools?q=&group=&status=&cursor=&limit=` | 관리자 | 술 찾기(숨긴 술 포함) |
| POST | `/admin/sools` | 관리자 | 술 넣기 |
| PUT | `/admin/sools/{id}` | 관리자 | 술 고치기 |
| DELETE | `/admin/sools/{id}` | 관리자 | 술 숨기기(지우지 않음) |
| POST | `/admin/sools/{id}/restore` | 관리자 | 숨긴 술 되살리기 |
| GET | `/admin/experiences?q=&status=&cursor=&limit=` | 관리자 | 체험하는 곳 찾기(숨긴 곳 포함) |
| POST | `/admin/experiences` | 관리자 | 체험하는 곳 넣기 |
| PUT | `/admin/experiences/{slug}` | 관리자 | 체험하는 곳 고치기 |
| DELETE | `/admin/experiences/{slug}` | 관리자 | 체험하는 곳 숨기기(지우지 않음) |
| POST | `/admin/experiences/{slug}/restore` | 관리자 | 숨긴 곳 되살리기 |
| POST | `/admin/ai/plan` | 관리자 | 말로 시킨 일을 AI(Gemini)가 일 목록으로 짜 보여 주기(DB 안 바뀜) |
| POST | `/admin/ai/apply` | 관리자 | 확인한 일 반영(서버가 다시 검사) |
| GET | `/weather` | - | 제주시·서귀포시 오늘부터 4일 날씨 |
| POST | `/agent/plan` | - | AI 일정 짜기 |
| GET | `/me` | 필요 | 로그인한 사용자 |
| GET | `/me/favorites` | 필요 | 찜한 관광지 목록 |
| POST | `/me/favorites` | 필요 | 찜 추가 |
| DELETE | `/me/favorites/{spot_id}` | 필요 | 찜 삭제 |
| GET | `/me/trips` | 필요 | 저장한 일정 목록 |
| POST | `/me/trips` | 필요 | 일정 저장 |
| DELETE | `/me/trips/{id}` | 필요 | 일정 삭제 |

### GET /status

배포한 뒤 문제가 생기면 가장 먼저 여는 주소입니다. 키 값은 나오지 않고 "있다/없다"만 나옵니다.

```json
{ "database": "ok", "spots": 68, "ai": "ai", "login": "on", "photos": 55 }
```

- `database`: `ok` 또는 `error`(DB 주소·키가 틀렸거나 테이블이 없음). `error` 면 `spots` 는 `null`.
- `spots`: 관광지 수. `0` 이면 데이터를 아직 넣지 않은 것.
- `ai`: `ai`(AI 키가 있어 AI 로 일정을 짬) 또는 `rule`(키가 없어 규칙으로만 짬).
- `login`: `on` 또는 `off`(Supabase 설정이 비어 있음).
- `photos`: 서버에 들어 있는 사진 수.

### GET /meta

```json
{
  "themes": ["바다", "오름", "숲", "폭포", "박물관", "체험", "카페", "시장", "역사", "아이와", "사진", "드라이브"],
  "areas": ["제주시", "서귀포시", "동부", "서부"],
  "categories": ["관광지", "문화시설", "축제", "레포츠", "쇼핑", "음식점"]
}
```

### GET /spots

쿼리(모두 선택):

| 이름 | 예 | 뜻 |
|---|---|---|
| `q` | `폭포` | 이름·한 줄 소개에서 찾기 |
| `theme` | `바다` | 테마 태그 하나 |
| `area` | `동부` | 지역 |
| `category` | `관광지` | 분류 |
| `indoor` | `true` / `false` | 실내 / 실외 |
| `page` | `1` | 쪽 번호(1부터) |
| `size` | `20` | 한 쪽 개수(1~50, 기본 20) |

응답:

```json
{ "items": [ Spot, ... ], "total": 42, "page": 1, "size": 20 }
```

### 술 주소의 언어 `lang` (모든 `/sools…` 주소 공통)

| 이름 | 값 | 뜻 |
|---|---|---|
| `lang` | `ko`(기본) · `en` | `en` 이면 술의 `name` · `brewery` · `intro` · `feature` · `awards` 를 영어로 바꿔 돌려줍니다. 그 밖의 값은 `422` |

- 응답 모양은 언어와 상관없이 같습니다(칸 이름이 그대로라 화면은 받은 글을 그대로 보여 주면 됩니다).
- 영어 글은 `api/data/sools_en.json` 에 있습니다(`api/tools/translate_sools.py` 로 한 번 만들고 사람이 확인). 영어가 없는 칸은 한국어 그대로 둡니다.
- `kind`(주종) · `address` · `id` 는 언어와 상관없이 한국어 원본 그대로입니다. 갈래로 거르기(`group`)가 주종 앞글자를 보기 때문입니다. 주종 · 도시 이름의 영어 표기는 화면이 정합니다.
- 추천(`/sools/pairing`, `/sools/taste`)은 `lang=en` 이어도 **고르는 방법은 같고**(한국어 원본 글을 읽음) 결과의 술만 영어로 바뀝니다. 이유 글(`reason`, `reasons`)은 한국어 그대로입니다.

### GET /sools

쿼리(선택):

| 이름 | 예 | 뜻 |
|---|---|---|
| `group` | `탁주` | 큰 갈래 하나(탁주 · 약주 · 증류주 · 과실주 · 리큐르). `탁주` 는 탁주(고도)·탁주(저도)를 함께 돌려줍니다. 그 밖의 값은 `422` |
| `lang` | `en` | 위 "술 주소의 언어" |

응답: 술 전부를 한 번에 돌려줍니다(40건이라 쪽을 나누지 않습니다). `source` 는 화면 아래에 보여 줄 데이터 출처입니다.

```json
{
  "items": [ Sool, ... ],
  "total": 40,
  "source": { "name": "한국농수산식품유통공사_전통주정보", "url": "https://www.data.go.kr/data/15048755/fileData.do", "version": "…", "license": "…", "picked": "…" }
}
```

### GET /sools/pairing

음식 이름을 받아 어울리는 술을 골라 줍니다. 각 술의 공공데이터 '특징'(어울리는 음식이 적힌 칸)을 읽어 고릅니다.
서버에 AI 키(`GEMINI_API_KEY`)가 있으면 **AI 추천을 먼저**, 그 뒤에 규칙으로 고른 술을 붙입니다.
키가 없거나 AI 가 실패 · 시간 초과(12초)면 규칙으로만 고르고(`mode: "rule"`), 화면은 그대로 동작합니다.

쿼리:

| 이름 | 예 | 뜻 |
|---|---|---|
| `food` | `삼겹살` | 음식 이름(1~30자, 필수). 비었거나 너무 길면 `422` |

헤더(화면이 붙임, 없어도 됨):

| 이름 | 뜻 |
|---|---|
| `X-Device-Id` | 화면이 처음 한 번 만들어 그 기기에 저장한 번호(영문 · 숫자 · `-` 8~64자). 무료 횟수를 기기마다 셉니다. 없거나 모양이 틀리면 IP 로 셉니다 |
| `X-Gemini-Key` | 사용자가 넣은 자기 Gemini API 키. 있으면 서버 키 대신 이 키로 AI 추천을 하고 무료 횟수를 쓰지 않습니다. **서버는 이번 요청에만 쓰고 저장하지도 로그에 남기지도 않습니다**(키는 그 기기에만 저장) |

#### AI 사용 횟수

서버 키로 받는 AI 추천은 **기기마다 3번까지 무료**입니다. 다 쓰면 AI 없이 규칙으로 고른 결과(`mode: "rule"`, "간단 추천")만 돌려주고,
화면은 "내 API 키를 넣으면 AI 추천을 계속 쓸 수 있어요" 안내를 보여 줍니다.

- 기기 번호를 바꿔 가며 쓰는 것을 막으려고, **같은 IP 는 하루 30번**까지만 무료 AI 를 씁니다(넘으면 `quota.limited: true`).
- 같은 IP 가 **1분에 10번**보다 많이 부르면 `429` 와 `{"detail": "너무 자주 찾았어요. 1분 뒤에 다시 해 주세요."}`.
- AI 가 실패해 규칙으로만 고른 때는 세지 않습니다.
- 횟수는 DB 의 `ai_usage` 표(`supabase/migrations/005_ai_usage.sql`, IP 는 해시로만 저장)에 둡니다. 표가 없으면 서버 메모리로 셉니다(서버가 다시 켜지면 0 부터).

응답의 `quota`:

```json
{ "free_total": 3, "free_left": 2, "own_key": false, "key_error": false, "limited": false }
```

- `free_left`: 남은 무료 횟수. `own_key`: 이번에 자기 키를 썼나. `key_error`: 자기 키가 틀려(또는 모양이 틀려) AI 를 못 씀 → 화면은 "키를 확인해 주세요".

고르는 순서:

0. **AI 추천**(점수 3, `mode: "ai"` 일 때만): 술 40가지의 이름 · 주종 · 도수 · 특징을 AI 에 주고, 그 음식에 어울리는 술을 3가지까지 이유와 함께 고르게 합니다. **목록에 있는 술 id 만 받고, AI 가 지어낸 술은 버립니다.** 표에 없는 음식(예: 마라탕, 티라미수)도 AI 가 알아봅니다.
1. **바로 언급**(점수 2): 그 술의 특징에 음식 이름이 그대로 나옴. 띄어쓰기는 무시합니다(`광어회` = `광어 회`).
2. **같은 음식 갈래**(점수 1): 음식이 속한 갈래(해산물 · 돼지고기 · 소고기 · 닭 · 오리 · 매콤한 음식 · 치즈 · 디저트 · 양식 · 보양식)의 다른 음식이 특징에 나옴. 예: `광어회` → 해산물 → "방어회", "초밥"이 적힌 술.

`reason` 은 화면에 그대로 보여 줄 짧은 이유입니다. 규칙은 `직접 언급: 음식` 또는 `갈래: 특징에 나온 낱말`(둘이 같으면 갈래만), AI 는 AI 가 쓴 한 문장(60자까지)입니다. 각 술의 `by` 는 누가 골랐는지(`ai` / `rule`)입니다. 같은 술은 한 번만 나옵니다. 점수가 높은 술부터, 같으면 목록 순서대로 돌려줍니다. **가장 잘 맞는 3가지**까지만 돌려줍니다(AI 추천이 먼저, 남는 자리는 규칙 결과). 맞는 술이 없으면 `items` 가 빈 목록입니다.

```json
{
  "food": "삼겹살",
  "mode": "ai",
  "families": ["돼지고기"],
  "items": [
    { "sool": Sool, "score": 3, "by": "ai", "reason": "감귤 향이 기름진 삼겹살 맛을 산뜻하게 정리해 줘요" },
    { "sool": Sool, "score": 2, "by": "rule", "reason": "직접 언급: 삼겹살" },
    { "sool": Sool, "score": 1, "by": "rule", "reason": "돼지고기: 수육" }
  ],
  "total": 3,
  "quota": { "free_total": 3, "free_left": 2, "own_key": false, "key_error": false, "limited": false }
}
```

### GET /sools/taste

세 가지 질문의 답으로 술을 골라 줍니다. AI 없이 규칙으로만 계산하므로 같은 답에는 늘 같은 결과가 나옵니다.

쿼리(모두 필수, 정해진 값 밖이면 `422`):

| 이름 | 값 | 뜻 |
|---|---|---|
| `strength` | `light` · `medium` · `strong` | 가볍게(13도 미만) · 적당히(13~25도 미만) · 진하게(25도 이상). 40가지가 13 · 13 · 14로 고르게 나뉘는 경계 |
| `taste` | `sweet` · `sour` · `bitter` · `clean` | 달콤한 · 새콤상큼한 · 쌉쌀묵직한 · 깔끔담백한 |
| `scent` | `citrus` · `grain` · `herb` · `any` | 감귤 · 과일 / 곡물 · 누룩 / 꽃 · 약초 / 상관없음 |

점수(높은 술부터, 같으면 목록 순서):

- **도수**: 고른 범위 안이면 3점, 바로 옆 범위면 1점(도수 모름 · 1도 미만처럼 원본이 이상한 값은 0점).
- **맛**: 소개 글 · 특징에 그 맛을 뜻하는 낱말(예: 달콤 · 상큼 · 쌉쌀 · 깔끔)이 나오면 2점, 그 맛과 잘 맞는 주종이면 1점(달콤 → 리큐르 · 과실주 등).
- **재료 · 향**: 소개 글 · 특징에 그 재료 낱말(예: 감귤 · 좁쌀 · 동백)이 나오면 2점. `any` 는 0점.

0점인 술은 빼고 **가장 잘 맞는 3가지**까지 돌려줍니다. `reasons` 는 점수를 받은 까닭을 화면에 그대로 보여 줄 짧은 글입니다.

```json
{
  "items": [
    { "sool": Sool, "score": 7, "reasons": ["도수 13도(적당히)", "소개 글에 '상큼'", "재료: 감귤"] }
  ],
  "total": 1
}
```

### POST /sools/chat

**술 안내 챗봇**. 제주 술 · 어울리는 음식 · 양조장 방문을 묻고 답합니다. `?lang=en` 이면 영어로 답하고 술도 영어로 돌려줍니다.
머리글 `X-Device-Id` · `X-Gemini-Key` 는 `/sools/pairing` 과 같습니다.

본문(대화의 최근 10개까지, 마지막은 반드시 `user`. 글은 200자까지. 어기면 `422`):

```json
{ "messages": [
  { "role": "user", "text": "고소리술은 어떤 술이야?" },
  { "role": "bot", "text": "고소리술은 …" },
  { "role": "user", "text": "회랑 어울려?" }
] }
```

응답:

```json
{
  "reply": "네, 고소리술은 깔끔한 끝맛이라 기름진 방어회와 잘 맞아요.",
  "mode": "ai",
  "sools": [Sool],
  "quota": { "free_total": 10, "free_left": 9, "own_key": false, "key_error": false, "limited": false }
}
```

- `mode: "ai"`: AI 에게 우리 DB 의 술 목록과 대화를 주고 답하게 합니다. **답에 함께 보여 줄 술(`sools`, 3가지까지)은 목록에 있는 id 만 받고, 지어낸 술은 버립니다.** 답은 400자까지.
- `mode: "rule"`: AI 를 못 쓸 때(키 없음 · 실패 · 무료 다 씀). 마지막 질문에 술 이름이 있으면 그 술 소개, 음식 이름이 있으면 `/sools/pairing` 규칙으로 고른 술, 둘 다 없으면 쓰는 방법 안내를 돌려줍니다.
- 횟수: 위 "AI 사용 횟수"와 같은 방식이지만 따로 셉니다. **기기마다 하루 10번** 무료, 같은 IP 는 하루 50번, 1분에 10번 넘으면 `429`(음식 추천과 함께 셈).
- 술을 마시라고 부추기지 않고, 운전 · 미성년 · 건강을 물으면 마시지 말라고 답하게 합니다.

### GET /sools/{id}

술 하나(`Sool`). 없으면 `404`. `?lang=en` 이면 영어(위 "술 주소의 언어").

### GET /experiences · GET /experiences/{slug}

경험하기 화면의 자료: 제주에서 술 빚기 · 증류 체험을 하는 곳(`ExperiencePlace`)과 그 곳의 프로그램. 숨긴 곳은 나오지 않습니다. `?lang=en` 이면 영어.

```json
{
  "items": [{
    "slug": "gottbatt", "name": "제주곶밭", "area": "서귀포시 중문(상예동)", "kinds": ["진 증류", "감귤 막걸리 빚기"],
    "intro": "…", "address": "…", "contact": "064-739-1254", "booking": "…",
    "homepage": "https://…", "instagram": "", "source": "https://…", "checked": "2026-12-03",
    "photo": { "kind": "official", "src": "/images/official/….jpg", "alt": "…", "credit": "…", "license": "…", "page": "https://…" },
    "programs": [{ "title": "진(GIN) 증류 클래스", "what": "…", "duration": "2시간 내외", "price": "99,000원", "booking": "상시", "contact": "" }],
    "amenities": null
  }],
  "total": 4,
  "checked": "2026-12-03"
}
```

- `photo` · `amenities` 는 없으면 `null`(화면은 그 부분을 그리지 않음). 맨 위 `checked` 는 곳들 가운데 가장 최근에 원문을 확인한 날.
- 자료는 DB 표 `experience_places`(`supabase/migrations/007_experiences.sql`). 007 을 아직 실행하지 않은 DB 면 `api/data/experiences.json`(처음 4곳)으로 답합니다.
- 영어는 `api/data/experiences_en.json` 의 글(이름 · 지역 · 꼬리표 · 소개 · 주소 · 예약 · 사진 설명 · 편의 정보 · 프로그램 글)만 바꿉니다. 전화 · 링크 · 사진 파일은 언제나 DB 값. 프로그램 수가 한국어와 다르면 프로그램은 한국어 그대로.

### 선물 고르기 (`GET /sools/gift`)

`wish` 에 "부모님 환갑, 예산 5만 원대, 순한 걸로" 같은 글(1~80자, 빈칸만이면 `422`)을 넣으면 선물하기 좋은 술을 최대 3가지 돌려줍니다. 응답 모양은 `GET /sools/pairing` 과 같습니다(`food` 칸에 받은 글이 들어가고 `families` 는 빈 목록).

- 순서: AI 가 고른 술(`by: "ai"`) → 규칙이 고른 나머지(`by: "rule"`: 수상 이력 · 도수 · 갈래, 늘 같은 답). AI 를 못 쓰면 규칙만, `mode` 는 `"rule"`.
- 무료 횟수 · `X-Device-Id` · `X-Gemini-Key` · `429` 규칙이 **음식 추천과 같고 횟수도 함께 셉니다**(`quota`).
- AI 는 우리 DB 의 술 목록에서만 고르고, 목록에 없는 id 는 버립니다. 가격은 자료에 없어서 예산은 금액이 아니라 분위기로만 읽게 합니다.

### 관리자 (`/admin/…`)

관리자 한 사람이 술 정보를 찾고 · 넣고 · 고치고 · 숨기는 주소입니다. 모든 주소가 머리글 **`X-Admin-Password`** 를 확인합니다(값은 `api/.env` 의 `ADMIN_PASSWORD`).

- 비밀번호가 없거나 틀림 → `401`. 같은 IP 가 1분에 5번 틀리면 그 1분 동안 `429`(맞는 비밀번호여도).
- 서버에 `ADMIN_PASSWORD` 가 비어 있으면 → `503`(관리자 모드 꺼짐).
- DB 에 `supabase/migrations/006_sool_admin.sql`(`hidden` · `phone` 칸)이 없으면 쓰기 주소가 `503` 과 할 일을 돌려줍니다. 읽기 · 공개 주소는 그대로 돕니다.

`GET /admin/sools` 쿼리(모두 선택):

| 이름 | 뜻 |
|---|---|
| `q` | 이름 · 양조장 · 주종 · 주소에 들어간 글(60자까지). 띄어쓰기 · 대소문자 무시 |
| `group` | `/sools` 의 갈래와 같음 |
| `status` | `all`(기본) · `visible` · `hidden` |
| `cursor` | 앞 응답의 `next_cursor` 를 그대로(처음 쪽은 비움). 망가졌으면 `400` |
| `limit` | 한 번에 받을 수(1~100, 기본 20) |

응답: `{ "items": [AdminSool], "total": 3, "next_cursor": "WzMsImpl..." }`. `AdminSool` = `Sool` + `"hidden": false`.

**쪽 나누기(커서)**: 찾은 결과를 화면 순서(`sort_order`, 같으면 `id`)로 줄 세워 `limit` 개씩 줍니다. `total` 은 찾은 전체 수, `next_cursor` 는 다음 쪽을 부를 글이고 마지막 쪽이면 `null` 입니다. 화면은 커서 뜻을 몰라도 되고 받은 그대로 다시 보내면 됩니다. 쪽 번호가 아니라 "마지막으로 본 줄 다음부터"라서, 보는 사이에 숨기거나 넣어도 같은 줄이 두 번 나오거나 빠지지 않습니다. 찾는 글 · 갈래 · 상태를 바꾸면 커서 없이 처음부터 부릅니다.

`POST /admin/sools`(→ `201`) · `PUT /admin/sools/{id}` 본문(`SoolInput`, 어기면 `422`):

```json
{
  "name": "한라 생막걸리", "kind": "탁주(저도)", "abv": 6, "volume_ml": 750,
  "intro": "", "feature": "", "brewery": "○○양조장", "address": "", "homepage": "https://…",
  "phone": "064-000-0000", "awards": ["2026 ○○ 은상"], "lat": 33.4, "lng": 126.5
}
```

- 반드시: `name`(60자) · `kind`(30자) · `brewery`(60자). `abv` 0~100, `volume_ml` 1~20000, `homepage` 는 `http(s)://` 또는 빈 글, `phone` 은 숫자 · `+-()` · 빈칸만, `awards` 30줄 · 한 줄 100자.
- 새 술의 id 는 서버가 정합니다(`jeju-` + 가장 큰 번호 + 1). 순서는 맨 뒤.
- `DELETE` 는 **지우지 않고 숨깁니다**(`hidden: true`). 숨긴 술은 `/sools` · 추천 · 챗봇 · `/sools/{id}`(404)에 나오지 않고, `restore` 로 되살립니다.
- `phone` 이 비어 있으면 공개 주소는 `api/data/sool_phones.json` 의 번호를 씁니다.
- 영어 글(`api/data/sools_en.json`)은 바뀌지 않습니다. 고친 한국어는 `?lang=en` 화면에 바로 나오지 않고, 새 술은 영어 화면에서도 한국어로 나옵니다.

#### 관리자: AI 명령 (`/admin/ai/…`)

관리자가 입력창에 "한라 생막걸리(탁주 저도, 6%, 750ml, 한라양조) 넣어 줘", "jeju-011 소개 정리해 줘" 처럼 적으면 AI 가 술 · 체험 일을 짭니다. 비밀번호 · `401` · `429` · `503` 규칙은 위와 같습니다. 두 단계라서 AI 가 잘못 알아들어도 DB 는 안전합니다.

1. `POST /admin/ai/plan` 본문 `{ "message": "…" }`(1~2000자) → `{ "reply": "한 줄 안내", "actions": [AiAction] }`. **DB 를 바꾸지 않습니다.** AI(`ADMIN_AI_MODEL`, 기본 `gemini-3.5-flash`, 약 10초)가 없거나 실패하면 `503`.
2. `POST /admin/ai/apply` 본문 `{ "actions": [AiAction] }`(최대 20) → `{ "results": [{ "label": "…", "ok": true, "detail": "" }] }`. plan 에서 `error` 가 없던 일만 화면이 보내고, 서버가 **같은 검사를 다시 합니다**(화면이 보낸 값을 믿지 않음). 하나가 실패해도 나머지는 계속합니다.

`AiAction` = `{ "op", "target", "label", "fields", "error" }`

- `op`: `sool_create` · `sool_update` · `sool_hide` · `sool_restore` · `place_create` · `place_update` · `place_hide` · `place_restore`. 지우기는 없고 숨기기만 있습니다.
- `target`: 술 id · 체험 slug(체험 넣기는 새 slug). AI 가 고르는 target 은 실제 있는 id · slug 중에서만 고를 수 있습니다.
- `fields`: 넣을 칸(넣기) 또는 **바뀌는 칸만**(고치기). 고칠 때 나머지는 지금 값을 지킵니다. 합친 결과가 `SoolInput` · `ExperienceInput` 규칙(길이 · 범위)을 어기면 `error` 에 까닭이 적히고 반영하지 않습니다.
- `error`: 비어 있으면 반영해도 되는 일. 예: "없는 술입니다.", "바꿀 내용이 없어요.", "abv: Input should be less than or equal to 100".

#### 관리자: 경험하기 체험 (`/admin/experiences…`)

비밀번호 · `401` · `429` · `503`(꺼짐) 규칙은 위와 같습니다. DB 에 `007_experiences.sql` 이 없으면 찾기는 기본 4곳을 보여 주고, 쓰기 주소는 `503` 과 할 일을 돌려줍니다.

- `GET /admin/experiences?q=&status=`: `q` 는 곳 이름 · 지역 · 꼬리표 · 프로그램 이름에서 찾기(띄어쓰기 · 대소문자 무시), `status` 는 `all` · `visible` · `hidden`. `cursor` · `limit` 은 술과 같습니다(같으면 `slug` 로 줄 세움). 응답 `{ "items": [AdminExperience], "total": 4, "next_cursor": null }`, `AdminExperience` = `ExperiencePlace` + `"hidden": false`.
- `POST /admin/experiences`(→ `201`, 본문 `ExperienceCreate` = `ExperienceInput` + `slug`) · `PUT /admin/experiences/{slug}`(본문 `ExperienceInput`):

```json
{
  "slug": "hallim-brewery",
  "name": "한림 양조 체험장", "area": "제주시 한림읍", "kinds": ["막걸리 빚기"],
  "intro": "", "address": "", "contact": "064-000-0000", "booking": "사전 예약",
  "homepage": "https://…", "instagram": "", "source": "https://…", "checked": "2026-12-07",
  "programs": [{ "title": "막걸리 빚기", "what": "", "duration": "1시간", "price": "30,000원", "booking": "", "contact": "" }]
}
```

- 반드시: `name`(60자), 프로그램 1~20개(각 `title` 60자). `slug` 는 영문 소문자 · 숫자 · `-` 2~40자이고 **넣을 때만** 정합니다(주소가 되므로 고치지 않음). 같은 `slug` 가 있으면 `409`. `homepage` · `instagram` · `source` 는 `http(s)://` 또는 빈 글, `contact` 는 숫자 · `+-()` · 빈칸만, `checked` 는 `YYYY-MM-DD` 또는 빈 글, 꼬리표 10개 · 하나 30자. 어기면 `422`.
- `photo` · `amenities` 는 출처가 있는 자료라 이 주소로 고치지 않습니다(고치기는 그대로 두고, 새 곳은 `null`).
- `DELETE` 는 숨기기, `POST …/restore` 는 되살리기. 없는 곳은 `404`.
- 영어 글(`experiences_en.json`)은 바뀌지 않습니다(술과 같음).

### GET /weather

```json
{
  "rainy_today": true,
  "message": "오늘 제주는 비 소식이 있어요. 실내 코스를 추천해요.",
  "areas": [
    {
      "area": "제주시",
      "days": [
        { "date": "2026-12-01", "label": "비", "icon": "rain", "temp_min": 8.1, "temp_max": 12.4, "rain_prob": 80 }
      ]
    },
    { "area": "서귀포시", "days": [ ... ] }
  ]
}
```

- `icon`: `sun` · `cloud` · `rain` · `snow` · `fog`
- `days` 는 오늘부터 4일. 날씨 서비스가 응답하지 않으면 `503`.

### POST /agent/plan

요청:

```json
{ "message": "부모님과 2박 3일, 많이 걷지 않는 코스", "days": 2, "companions": "부모님", "start_date": "2026-12-01" }
```

- `message` 필수(1~500자). `days` 1~3(기본 2). `companions`, `start_date` 는 선택.

응답:

```json
{
  "mode": "ai",
  "answer": "짧은 설명 글",
  "itinerary": [ ... Itinerary ... ],
  "sources": [ Spot, ... ]
}
```

- `mode`: `ai`(AI 가 짠 일정) 또는 `rule`(AI 를 쓸 수 없을 때 규칙으로 짠 일정). 화면은 `rule` 일 때 "간단 추천" 표시를 붙입니다.
- `sources` 는 일정에 나온 관광지입니다. 일정의 `spot_id` 는 항상 `sources` 안에 있습니다.
- 하루 안의 항목은 오전 → 점심 → 오후 → 저녁 순으로 옵니다.
- 글에서 말한 관광지는 먼저 넣습니다(규칙 방식은 하루 3곳까지). 다 넣지 못하면 `answer` 에 넣지 못한 곳을 적어 줍니다.

### GET /me

```json
{ "id": "사용자 UUID", "email": "user@example.com" }
```

### 찜

- `GET /me/favorites` → `[ Spot, ... ]` (최근에 찜한 순)
- `POST /me/favorites` 요청 `{ "spot_id": 12 }` → `201` `{ "spot_id": 12 }` (이미 찜했어도 201, 없는 관광지면 404)
- `DELETE /me/favorites/12` → `204` (본문 없음)

### 저장한 일정

- `GET /me/trips` → `[ { "id": 3, "title": "부모님과 제주", "itinerary": [ ... ], "created_at": "2026-12-01T03:00:00+00:00" } ]`
- `POST /me/trips` 요청 `{ "title": "부모님과 제주", "itinerary": [ ... ] }` → `201` 저장된 일정
- `DELETE /me/trips/3` → `204` (내 일정이 아니면 404)
