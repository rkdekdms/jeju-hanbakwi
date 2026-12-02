// 길찾기 주소: 한글 이름이 인코딩되는지, 공급자마다 위도 · 경도 순서가 맞는지 확인합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/directions.dart';

void main() {
  const name = '제주 양조장';
  const encoded = '%EC%A0%9C%EC%A3%BC%20%EC%96%91%EC%A1%B0%EC%9E%A5';
  const lat = 33.51;
  const lng = 126.52;

  test('네이버 앱: dlat=위도, dlng=경도, 이름 인코딩, appname', () {
    expect(
      naverAppUri(name, lat, lng).toString(),
      'nmap://route/car?dlat=33.51&dlng=126.52&dname=$encoded&appname=com.goldmagnet.jeju_hanbakwi',
    );
  });

  test('네이버 웹: ex=경도, ey=위도(앱과 반대 순서)', () {
    final uri = naverWebUri(name, lat, lng);
    expect(
      uri.toString(),
      'https://m.map.naver.com/route.nhn?menu=route&ename=$encoded&ex=126.52&ey=33.51&pathType=0&showMap=true',
    );
    expect(uri.queryParameters['ename'], name);
    expect(uri.queryParameters['ex'], '126.52');
    expect(uri.queryParameters['ey'], '33.51');
  });

  test('카카오 앱: ep=위도,경도, 자동차', () {
    expect(kakaoAppUri(lat, lng).toString(), 'kakaomap://route?ep=33.51,126.52&by=CAR');
  });

  test('카카오 웹: 이름,위도,경도 순서이고 한글 이름이 인코딩된다', () {
    expect(kakaoWebUri(name, lat, lng).toString(), 'https://map.kakao.com/link/to/$encoded,33.51,126.52');
  });

  test('카카오 웹: 이름 속 쉼표는 %2C 로 바뀌어 위도 · 경도 칸이 밀리지 않는다', () {
    final uri = kakaoWebUri('술,집', lat, lng);
    expect(uri.toString(), 'https://map.kakao.com/link/to/%EC%88%A0%2C%EC%A7%91,33.51,126.52');
    // 쉼표로 나누면 정확히 세 칸(이름 · 위도 · 경도)
    expect(uri.toString().split('/').last.split(','), hasLength(3));
  });
}
