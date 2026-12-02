/// 서버에 묻는 화면의 상태. 화면은 이 값을 보고 안내 · 진행 표시 · 오류 · 결과 중 하나를 그립니다.
enum LoadStatus { idle, loading, error, ready }
