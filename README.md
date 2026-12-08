# 탐라아라길 — 제주 양조장과 전통주를 지도에서 찾는 서비스

## 목차
1. [소개](#1-소개)  2. [화면](#2-화면)  3. [주소](#3-주소웹서버영상포트폴리오)
4. [구조 그림](#4-구조-그림)  5. [쓴 기술](#5-쓴-기술)  6. [내가 직접 한 일](#6-내가-직접-한-일)
7. [막혔던 것과 해결](#7-막혔던-것과-해결)  8. [배운 점](#8-배운-점)  9. [출처](#9-출처)

## 1. 소개
제주 양조장 16곳과 전통주 40가지를 지도에서 찾고, 먹고 싶은 음식이나 내 취향에 맞는 제주 술을 추천받는 웹·앱 서비스입니다. 술 카드에 별점과 즐겨찾기를 남기고, 제주 술로 만드는 홈 칵테일 노트와 술 빚기·증류 체험 장소(경험하기)도 볼 수 있습니다. 만 19세 이상 확인 후 들어가며, 한국어·영어 화면을 지원합니다.

## 2. 화면
| 연령 확인 | 지도 | 핀 팝업(길찾기) |
|---|---|---|
| ![연령 확인](portfolio/captures/web_01_연령확인.jpg) | ![지도](portfolio/captures/web_02_지도_홈.jpg) | ![핀 팝업](portfolio/captures/web_15_핀_팝업_길찾기.jpg) |

| 음식 추천 | 취향 추천 | 경험하기 |
|---|---|---|
| ![음식 추천](portfolio/captures/web_27_음식추천_삼겹살_결과.jpg) | ![취향 추천](portfolio/captures/web_30_취향추천_결과.jpg) | ![경험하기](portfolio/captures/web_43_경험하기_상세_위.jpg) |

화면 캡처 전체는 [portfolio/captures](portfolio/captures) 에 있습니다.

## 3. 주소(웹·서버·영상·포트폴리오)
- 웹: https://jeju-hanbakwi-web-nu.vercel.app/
- 서버(API): https://jeju-hanbakwi-api-six.vercel.app/health
- 기능 소개 영상: [portfolio/video/탐라아라길_기능소개.mp4](portfolio/video/탐라아라길_기능소개.mp4)
- 포트폴리오: [portfolio/탐라아라길_포트폴리오_강다은.pptx](portfolio/탐라아라길_포트폴리오_강다은.pptx)

## 4. 구조 그림
화면(웹·앱)은 서버(FastAPI)만 부르고, 서버가 DB(Supabase)·AI(Gemini)·공공데이터를 다룹니다. 자세한 구조는 [docs/architecture.md](docs/architecture.md), 공공데이터 연결은 포트폴리오 pptx 에 그림으로 있습니다.

```
웹(Next.js) ─┐
             ├─▶ 서버(FastAPI) ─▶ DB(Supabase)
앱(Flutter) ─┘        └────────▶ AI(Gemini)
```

## 5. 쓴 기술
| 구분 | 기술 |
|---|---|
| 웹 | Next.js · TypeScript |
| 앱 | Flutter(Dart) |
| 서버 | FastAPI(Python) · pytest |
| DB·로그인 | Supabase(DB, 구글 로그인) |
| AI·데이터 | Gemini(음식 추천), 공공데이터포털 전통주정보, Open-Meteo |
| 지도 | OpenStreetMap 타일 |
| 배포 | Vercel |

## 6. 내가 직접 한 일
- 공공데이터포털 전통주 자료에서 제주 술만 추려 DB 에 넣고, 지도·카드로 보이게 했습니다.
- 음식 입력 추천(AI)과 취향 추천, 홈 칵테일 · 내 칵테일 노트, 별점 · 즐겨찾기, 경험하기(체험 장소 상세)를 더했습니다.
- 같은 화면을 웹과 앱(Flutter)으로 만들고, 데이터는 둘 다 서버 주소로만 받게 층을 나눴습니다.

## 7. 막혔던 것과 해결
- **공공데이터가 그대로는 안 맞음**: 분류가 틀린 술이 있었습니다. 규칙을 복잡하게 하지 않고 `transform.py` 의 `CORRECTIONS` 표에 한 줄씩 더해 고쳤습니다. 사진 출처는 `docs/photo-credits.md` 에 정리했습니다.
- **웹과 앱 화면이 다르게 보임**: 에뮬레이터로 직접 눌러 보며 크기와 버튼 위치를 앱에서 다시 맞췄습니다.
- **지도 바탕 타일**: 산(오름) 표시가 거슬려 Esri 지도로 바꿔 봤지만 어울리지 않아 되돌리고 기존 OSM 타일을 유지했습니다(커밋 기록에 남아 있음).
- **Vercel 하루 배포 한도(100건)**: 푸시마다 Preview 배포가 생겨 한도가 찼습니다. 커밋을 모았다가 한 번에 푸시하고, `my-jeju` 의 자동 Preview 배포를 끄는 방법을 찾았습니다.
- **서버 정리**: 서버가 꺼져 있어도 화면이 죽지 않도록 불러오는 중 · 결과 없음 · 오류 상태를 모든 화면에 만들었습니다.

## 8. 배운 점
- 코딩을 거의 못 해도 AI한테 "이런 화면 만들어 줘", "여기 좀 바꿔 줘"라고 말로 시키면서 웹 서비스를 하나 만들 수 있다는 게 제일 놀라웠다. 다만 한 번에 딱 맞게 나오는 경우는 별로 없어서, 결과를 보고 "여기는 이렇게 고쳐 줘"를 여러 번 반복해야 했다.
- 웹 하나가 화면만 있는 게 아니라 서버, DB, 배포(Vercel), 지도·길찾기 같은 여러 개가 붙어서 돌아간다는 걸 처음 알았다. 오류가 나면 화면 문제인지 서버 문제인지부터 나눠서 보게 됐다.
- 공공데이터 파일을 받아서 정리하고 DB에 넣으니까 지도에 핀이 뜨고 술 카드가 생겼다. 데이터가 실제 화면이 되는 게 신기했다. 그런데 데이터에 틀린 분류나 사진 출처 문제가 있어서, 그냥 가져다 쓰면 안 되고 확인하고 고쳐야 한다는 것도 알았다.
- 웹에서 잘 보이던 화면이 앱에서는 크기나 버튼 위치가 달라서 다시 손봐야 했다. 에뮬레이터로 직접 눌러 봐야 알 수 있었다.
- 아직 완성도가 부족한 부분도 많고 내가 코드를 다 이해한 건 아니다. 그래도 기획부터 배포까지 한 번 끝까지 해 봤다는 경험이 가장 큰 배움이었다.

## 9. 출처
- 공공데이터포털 한국농수산식품유통공사_전통주정보(파일 데이터), 사진 출처는 [docs/photo-credits.md](docs/photo-credits.md)
- 이 저장소는 수업 샘플(lsy3709/jeju-hanbakwi)에서 시작해 내 과제로 이어 만들었습니다.

---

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
