# 탐라아라길 — 앱 (Flutter)

웹(`web/`)의 탐라아라길 화면을 그대로 옮긴 앱입니다. 제주 양조장 지도, 음식 · 취향으로 고르는 제주 술 추천, 술 빚기 체험을 보여 줍니다.
앱의 뼈대(api_client · 컨트롤러 · 테마 · 상태 화면)는 main 브랜치의 앱 샘플에서 가져왔고, 화면은 모두 웹을 보고 새로 만들었습니다.

| 웹 | 앱 |
|---|---|
| 나이 확인 창 `components/tamra/AgeGate.tsx` | `screens/age_gate.dart` (앱을 켤 때마다 물음, 확인 전에는 서버도 부르지 않음) |
| 지도 `/` `SoolExplorer` · `BreweryMap` · `SoolShelf` · `SoolGrid` | 지도 탭 `screens/map_screen.dart` · `widgets/brewery_map.dart` · `widgets/sool_gallery.dart` |
| 추천 `/pairing` `PairingSearch` · `TasteQuiz` | 추천 탭 `screens/recommend_screen.dart` · `screens/recommend/` |
| 경험하기 `/visit` | 경험하기 탭 `screens/visit_screen.dart` |
| `lib/sool.ts` (계산) · `lib/experiences.ts` (체험 데이터) | `sool_utils.dart` · `experiences.dart` |
| `lib/brand.ts` (문구) · `globals.css` (색) | `brand.dart` · `theme.dart` |

## 실행 방법

서버(`api/`, 8000)와 웹(`web/`, 3000)을 먼저 켜 둡니다.

```bash
flutter pub get
cp env.example.json env.json        # Windows PowerShell 은 copy 를 쓰세요
flutter run -d chrome --dart-define-from-file=env.json       # 크롬
flutter run --dart-define-from-file=env.json                 # 안드로이드 에뮬레이터
```

## 설정 값 (`env.json`)

- `API_URL`: 서버(FastAPI) 주소. 술 목록 · 추천을 여기서 받습니다. 에뮬레이터는 `http://10.0.2.2:8000`, 크롬은 같은 값을 넣어도 `localhost` 로 바꿔 씁니다.
- `WEB_URL`: 웹(Next.js) 주소. **술 상품 사진 · 체험 사진은 웹이 가지고 있어서**(`docs/api.md` 의 `image_url`) 앱이 이 주소에서 받아 옵니다.
  웹이 꺼져 있거나 사진 파일이 없으면 상품 사진 대신 갈래 이름(글자 칸)을 보여 줍니다.
- 즐겨찾기(술 카드의 ♡)는 로그인이 없는 앱이라 서버가 아니라 **이 기기에만** 저장합니다(`shared_preferences`, `controllers/favorites_controller.dart`). 앱을 지우거나 다른 폰에서 열면 없습니다.
- 배포본으로 보려면 두 값을 배포 주소로 바꿉니다(예: `https://jeju-hanbakwi-api-six.vercel.app`, `https://jeju-hanbakwi-web-nu.vercel.app`).

로그인 · 비밀 키는 쓰지 않습니다(웹도 쓰지 않음).

## 안드로이드 빌드가 안 될 때

- 이 앱은 Flutter 3.50 기준(Gradle 9.5.0 · AGP 9.3.1 · Java 17)입니다. **JDK 17~21** 이 필요합니다.
  Android Studio 에 딸린 Java 가 25 면 Gradle 오류가 나므로 JDK 21 을 받아 `flutter config --jdk-dir="JDK 폴더"` 로 지정하세요.
- "NDK 28.2… not found" 가 나오면 Android Studio 의 SDK Manager(SDK Tools → NDK)에서 설치하거나
  `%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\android.exe sdk install ndk/28.2.13676358` 를 실행하세요.

## 검사 명령

```bash
flutter analyze   # 정적 분석
flutter test      # 단위 · 위젯 테스트
```

## 폴더 안내 (`lib/`)

화면은 "그리기"만, 상태와 데이터 불러오기는 "컨트롤러"가 맡습니다. 컨트롤러는 위젯 없이 `test/controllers/` 에서 시험합니다.

| 폴더 · 파일 | 하는 일 |
|---|---|
| `main.dart`, `app.dart` | 앱 시작점과 기본 틀(어두운 테마, 나이 확인 → 탭). `app_scope.dart` 는 화면 어디서든 api 를 꺼내 쓰는 통로 |
| `screens/` | 화면. `home_shell.dart` 가 탭 3개(지도 · 추천 · 경험하기)와 맨 위 학습용 표시 줄을 맡음 |
| `controllers/` | 화면 상태: `sools_controller`(술 목록 · 고른 갈래 · 고른 양조장), `pairing_controller`(음식 추천), `taste_controller`(취향 추천), `age_gate_controller`(나이 확인) |
| `widgets/` | 여러 화면이 쓰는 작은 위젯: 술 카드 · 진열장, 양조장 지도, 칩, 사진, 링크, 상태 상자 |
| `models/sool.dart` | 서버 응답 모양(Sool, /sools · /sools/pairing · /sools/taste) |
| `api/api_client.dart` | 서버와 통하는 **유일한 문**. 화면과 컨트롤러는 http 를 직접 부르지 않음 |
| `sool_utils.dart` | 거르기 · 양조장 묶기 · 글 만들기 순수 함수(웹 `lib/sool.ts` 와 같은 일) |
| `experiences.dart` | 경험하기 임시 데이터(웹 `lib/experiences.ts` 와 같은 내용 — 고칠 때 두 곳 함께) |
| `config.dart`, `brand.dart`, `theme.dart` | 설정 값 읽기 / 서비스 이름 · 문구 / 색 · 모서리 |

## 이걸 바꾸려면 어디를 고치나

| 바꾸고 싶은 것 | 고칠 곳 |
|---|---|
| 서비스 이름, 화면 문구, 취향 질문 · 보기 | `lib/brand.dart` (웹 `brand.ts` 도 함께) |
| 색, 모서리 둥글기 | `lib/theme.dart` (`AppColors`, `AppRadius`) — 값은 이 한 곳에서만 정의 |
| 탭(이름 · 아이콘 · 순서) | `lib/screens/home_shell.dart` 의 `_tabs` 와 `IndexedStack` 의 화면 순서 |
| 체험 내용 · 요금 · 확인한 날 | `lib/experiences.dart` (웹 `experiences.ts` 도 함께) |
| 서버 주소, 사진을 받을 웹 주소 | `env.json` (`API_URL`, `WEB_URL`). 읽는 곳은 `lib/config.dart` |
| 새 API 메서드 추가 | ① `docs/api.md` ② `lib/models/` ③ `lib/api/api_client.dart` ④ 컨트롤러 ⑤ `test/api_client_test.dart` |

## 웹과 다른 점

- 제목 글꼴: 웹은 명조(Noto Serif KR), 앱은 글꼴 파일을 늘리지 않으려고 함께 넣은 Pretendard 굵은 글씨를 씁니다.
- 지도 핀을 누르면 웹은 말풍선, 앱은 아래에서 올라오는 창으로 "이 양조장 술만 보기"를 보여 줍니다.
- 술 목록: 폭 640 미만은 3열 진열장(9개씩), 그 이상은 큰 카드 2~3열(6개씩) — 웹과 같은 기준입니다.
