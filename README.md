# 제주 한 바퀴

> **내 과제 브랜치(my-jeju)입니다.** 웹은 탐라아라길 화면이고, `step-2` 의 서버 첫 API(`api/`) · DB 테이블(`supabase/`) · 로컬 연습용 DB(`dev/`, Docker)를 합쳤습니다. 첫 화면은 제주 양조장 지도이고, 지도와 '제주의 술'(공공데이터 제주 40건)은 서버 `GET /sools` 에서 받습니다(DB `sools` 테이블). 술 도감 · 양조장 소개는 아직 임시 데이터입니다. 완성본은 main 브랜치.
> 앱(`app/`, Flutter)은 main 의 앱 샘플 구조를 가져와 탐라아라길 웹 화면(나이 확인 · 지도 · 추천 · 경험하기)을 그대로 옮겼습니다. 데이터는 웹과 같은 서버 주소(`/sools` …)에서 받습니다.

취향에 맞는 제주 관광지를 찾아보는 여행 서비스. 수업에서 한 걸음씩 따라 만들어 보는 샘플입니다.

| 폴더 | 내용 |
|---|---|
| `web/` | 웹 화면 (Next.js, Tailwind) |
| `app/` | 앱 화면 (Flutter) — 웹과 같은 탐라아라길 화면 |
| `api/` | 서버 (FastAPI) · 테스트 |
| `supabase/` | DB 테이블 정의 (SQL) · 임시 데이터 |
| `dev/` | Docker 로 띄우는 로컬 연습용 DB |
| `docs/` | [화면·디자인 기준](docs/design.md) 등 문서 |

## 처음 실행하기

준비물: Node.js 22 이상 · Python 3.12 이상 · Docker Desktop. 폴더는 `C:\work\jeju-hanbakwi` 처럼 **영문 경로**에 두세요.
명령은 모두 **저장소 폴더**(예: `C:\work\jeju\jeju-hanbakwi`)에서 PowerShell 로 실행합니다.

### 1. 로컬 DB 켜기 (Docker Desktop)

Docker Desktop 을 먼저 실행해 둡니다. 처음 켤 때 `supabase/migrations` 의 테이블이 자동으로 만들어집니다.

```powershell
docker compose -f dev/docker-compose.yml up -d      # 켜기
docker compose -f dev/docker-compose.yml ps         # 상태 보기
docker compose -f dev/docker-compose.yml down       # 끄기 (데이터는 남음)
docker compose -f dev/docker-compose.yml down -v    # 데이터까지 지우고 끄기
```

임시 관광지 12건 넣기(한 번만):

```powershell
Get-Content supabase/seed_step2.sql -Raw | docker compose -f dev/docker-compose.yml exec -T db psql -U postgres -d postgres
```

제주의 술 40건(내 과제) 넣기 — 새로 만든 DB 에는 자동으로 들어갑니다. 이미 켜 둔 DB 에는 한 번 실행합니다:

```powershell
Get-Content supabase/migrations/003_sools.sql -Raw | docker compose -f dev/docker-compose.yml exec -T db psql -U postgres -d postgres
Get-Content supabase/seed_sools.sql -Raw | docker compose -f dev/docker-compose.yml exec -T db psql -U postgres -d postgres
docker compose -f dev/docker-compose.yml restart rest     # 새 테이블을 알아보게 합니다
```

이미 켜 둔 DB 에 좌표 · 사진 칸(004)을 더할 때:

```powershell
Get-Content supabase/migrations/004_sool_location_photo.sql -Raw | docker compose -f dev/docker-compose.yml exec -T db psql -U postgres -d postgres
```

상품 사진(학습용, git 에 없음)은 PC 마다 한 번 받습니다. 없으면 화면은 갈래 사진으로 대신합니다:

```powershell
api\.venv\Scripts\python.exe api/tools/fetch_product_photos.py
```

받은 사진의 배경을 지워(누끼) 투명 PNG 로 바꿉니다. AI 모델 라이브러리가 커서 서버와 다른 가상환경에 설치하고, 처음 실행할 때 모델(약 180MB)을 한 번 내려받습니다. 끝나면 CSV 의 사진 파일 이름이 `.png` 로 바뀌므로 아래 줄대로 `seed_sools.sql` 을 다시 만들어 넣으세요. 모델이 잘못 지운 사진은 `cut_product_backgrounds.py` 의 `FIXES` 표에 한 줄 더해 고칩니다:

```powershell
py -3.12 -m venv api/tools/.venv
api\tools\.venv\Scripts\python.exe -m pip install -r api/tools/requirements-photo.txt
api\tools\.venv\Scripts\python.exe api/tools/cut_product_backgrounds.py
```

술 데이터를 고치려면 `supabase/data/jeju-sool-public.csv` 를 고친 뒤 `api\.venv\Scripts\python.exe api/tools/make_sool_seed.py` 로 `seed_sools.sql` 을 다시 만들고 위 두 번째 줄을 실행합니다.

### 2. 서버 (api)

처음 한 번:

```powershell
cd api
python -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
copy .env.example .env      # 로컬 DB 를 쓸 때: SUPABASE_URL=http://localhost:54321, SUPABASE_SERVICE_ROLE_KEY=local.dev.key
cd ..
```

켜기 / 끄기:

```powershell
api\.venv\Scripts\python.exe -m uvicorn main:app --reload --app-dir api    # 켜기 (끄기: 그 터미널에서 Ctrl+C)
```

http://localhost:8000/docs 에서 주소를 직접 눌러 볼 수 있습니다. 테스트: `cd api; .venv\Scripts\python.exe -m pytest -q`

### 3. 웹 (web)

```powershell
cd web
npm install
npm run dev
```

http://localhost:3000 에서 첫 화면을 확인합니다. (끄기: Ctrl+C)

### 4. 앱 (app, Flutter)

```powershell
cd app
flutter pub get
copy env.example.json env.json
flutter run -d chrome --dart-define-from-file=env.json      # 크롬
flutter run --dart-define-from-file=env.json                # 안드로이드 에뮬레이터
```

서버(8000)와 웹(3000)을 먼저 켜 둡니다. 술 사진은 웹이 가지고 있어서 앱이 웹 주소(`WEB_URL`)에서 받아 옵니다. 자세한 것은 [app/README.md](app/README.md).

## 첫 배포 (GitHub → Vercel)

1. 이 폴더를 GitHub 저장소로 올립니다(push).
2. Vercel 에 로그인해 **Add New > Project** 에서 그 저장소를 가져옵니다(Import).
3. **Root Directory** 를 `web` 으로 지정합니다.
4. **Deploy** 를 누르고, 끝나면 나오는 배포 주소(`https://….vercel.app`)를 열어 확인합니다.

## VS Code 에서 작업하기

1. VS Code 에서 **이 저장소 폴더 하나**를 엽니다. (`파일 > 폴더 열기`) 오른쪽 아래에 뜨는 "권장 확장 설치"를 누릅니다.
2. `Ctrl+Shift+P` → `Tasks: Run Task` 에서 고릅니다.

| 작업 | 하는 일 |
|---|---|
| 1. 서버 실행 (api · localhost:8000) | 서버를 띄움 |
| 2. 웹 실행 (web · localhost:3000) | 웹 개발 서버를 띄움 |
| 서버 + 웹 함께 실행 | 둘을 한 번에 |
| 검사: 서버 테스트 (pytest) | 서버 테스트 |
| 검사: 웹 (lint · 타입 · 테스트) | 고친 뒤 깨진 곳이 없는지 확인 |

## 내 주제로 바꾸기

`web/src/lib/brand.ts`(이름·문구)와 `web/src/app/globals.css`(색)를 고칩니다.
