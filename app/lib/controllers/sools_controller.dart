import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/sool.dart';
import '../sool_utils.dart';
import 'load_status.dart';
import 'safe_notifier.dart';

/// 지도 탭의 상태: 술 목록 불러오기 + 고른 갈래 + 고른 양조장(핀).
/// 거르기 · 양조장 묶기는 sool_utils.dart 의 순수 함수가 하고, 여기는 무엇을 골랐는지만 기억합니다.
class SoolsController extends ChangeNotifier with SafeNotifier {
  SoolsController(this._api);
  final ApiClient _api;

  LoadStatus status = LoadStatus.loading;
  String? error;
  SoolList? data;

  String? group; // null = 전체
  BreweryPin? selected; // null = 모든 양조장

  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final result = await _api.getSools();
      if (isDisposed) return;
      data = result;
      status = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed) return;
      error = e.message;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  List<Sool> get all => data?.items ?? const [];

  /// 모든 술의 양조장(첫 줄 숫자에 씀)
  List<BreweryPin> get allPins => breweriesOf(all);

  /// 고른 갈래의 술
  List<Sool> get byGroup => filterByGroup(all, group);

  /// 지도에 그릴 핀(고른 갈래 안에서)
  List<BreweryPin> get pins => breweriesOf(byGroup);

  /// 아래 목록에 보여 줄 술(갈래 + 양조장)
  List<Sool> get shown => filterByBrewery(byGroup, selected);

  int countOf(String? g) => filterByGroup(all, g).length;

  void chooseGroup(String? g) {
    group = g;
    selected = null; // 갈래를 바꾸면 고른 양조장은 풉니다(그 갈래에 없을 수 있어서)
    notifyListeners();
  }

  void select(BreweryPin? pin) {
    selected = pin;
    notifyListeners();
  }
}
