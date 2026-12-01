# 제주 한 바퀴

> **내 과제 브랜치(my-jeju)입니다.** 웹은 탐라아라길 화면이고, `step-2` 의 서버 첫 API(`api/`) · DB 테이블(`supabase/`) · 로컬 연습용 DB(`dev/`, Docker)를 합쳤습니다. 웹은 아직 서버와 연결하지 않았습니다(3일차). 완성본은 main 브랜치.

취향에 맞는 제주 관광지를 찾아보는 여행 서비스. 수업에서 한 걸음씩 따라 만들어 보는 샘플입니다.

| 폴더 | 내용 |
|---|---|
| `web/` | 웹 화면 (Next.js, Tailwind) |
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
