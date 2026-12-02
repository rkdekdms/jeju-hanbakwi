// 양조장까지 길찾기 주소를 만드는 순수 함수들. 화면 없이 테스트합니다.
// 지도 앱이 깔려 있으면 앱 주소(nmap:// · kakaomap://)로 바로 열고,
// 없으면 같은 목적지를 웹 주소로 엽니다. 그래서 공급자마다 앱 · 웹 두 가지를 만듭니다.
// 이름은 한글 · 쉼표가 들어가도 주소가 깨지지 않게 꼭 encodeComponent 로 감쌉니다.

/// 네이버 지도 앱이 우리 앱을 알아보도록 넘기는 패키지 이름.
const naverAppName = 'com.goldmagnet.jeju_hanbakwi';

/// 네이버 지도 앱: 자동차 길찾기(출발지는 앱이 지금 위치로 잡습니다).
Uri naverAppUri(String name, double lat, double lng) =>
    Uri.parse('nmap://route/car?dlat=$lat&dlng=$lng&dname=${Uri.encodeComponent(name)}&appname=$naverAppName');

/// 네이버 지도 웹(모바일). 웹 주소는 x=경도, y=위도 순서라 앱 주소와 거꾸로입니다.
Uri naverWebUri(String name, double lat, double lng) => Uri.parse(
  'https://m.map.naver.com/route.nhn?menu=route&ename=${Uri.encodeComponent(name)}'
  '&ex=$lng&ey=$lat&pathType=0&showMap=true',
);

/// 카카오맵 앱: 자동차 길찾기. 도착지는 "위도,경도" 순서입니다.
Uri kakaoAppUri(double lat, double lng) => Uri.parse('kakaomap://route?ep=$lat,$lng&by=CAR');

/// 카카오맵 웹. 주소 안에서 쉼표로 이름 · 위도 · 경도를 나누므로, 이름 속 쉼표는 %2C 로 바꿔야 합니다.
Uri kakaoWebUri(String name, double lat, double lng) =>
    Uri.parse('https://map.kakao.com/link/to/${Uri.encodeComponent(name)},$lat,$lng');
