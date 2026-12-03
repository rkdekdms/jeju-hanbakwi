import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/sool.dart';
import '../ratings.dart';
import '../sool_utils.dart';
import 'favorites_controller.dart';
import 'language_controller.dart';
import 'load_status.dart';
import 'ratings_controller.dart';
import 'safe_notifier.dart';

/// 지도 탭의 상태: 술 목록 불러오기 + 고른 갈래(또는 즐겨찾기) + 고른 양조장(핀).
/// 거르기 · 양조장 묶기는 sool_utils.dart 의 순수 함수가 하고, 여기는 무엇을 골랐는지만 기억합니다.
class SoolsController extends ChangeNotifier with SafeNotifier {
  SoolsController(this._api, this._favorites, this._language, [this._ratings]) {
    // 별점을 바꾸면 '내 별점 높은 순' 목록 · 칩 숫자도 바로 바뀌게 합니다.
    _ratings?.addListener(notifyListeners);
    // 즐겨찾기 화면에서 하트를 빼면 목록에서도 바로 빠지도록 즐겨찾기 바뀜을 따라 다시 알립니다.
    _favorites.addListener(notifyListeners);
    // 술 이름 · 소개는 서버가 언어별로 주므로, 언어를 바꾸면 새 언어로 다시 받아 옵니다.
    _language.addListener(load);
  }
  final ApiClient _api;
  final FavoritesController _favorites;
  final LanguageController _language;
  final RatingsController? _ratings; // 없으면(옛 테스트) 별점 칩은 0

  LoadStatus status = LoadStatus.loading;
  String? error;
  SoolList? data;

  String? group; // null = 전체
  bool onlyFavorites = false; // true = 즐겨찾기한 술만(이때 group 은 null)
  bool onlyRated = false; // true = 내 별점을 매긴 술만, 높은 순(이때 group 은 null)
  BreweryPin? selected; // null = 모든 양조장
  String query = ''; // 술 이름 · 양조장 검색어(갈래와 함께 걸러짐)

  // 언어를 빨리 두 번 바꾸면 앞의 응답이 늦게 올 수 있어, 마지막으로 부른 것만 반영합니다.
  int _ticket = 0;

  Future<void> load() async {
    final ticket = ++_ticket;
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final result = await _api.getSools(lang: _language.lang);
      if (isDisposed || ticket != _ticket) return;
      data = result;
      status = LoadStatus.ready;
      // 다시 받은 뒤에도 고른 양조장을 그대로 두되, 이름이 새 언어로 보이게 새 핀으로 바꿉니다.
      final key = selected?.key;
      selected = key == null ? null : allPins.where((p) => p.key == key).firstOrNull;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      error = e.message;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  List<Sool> get all => data?.items ?? const [];

  /// 모든 술의 양조장(첫 줄 숫자에 씀)
  List<BreweryPin> get allPins => breweriesOf(all);

  /// 고른 갈래의 술(즐겨찾기를 골랐으면 즐겨찾기한 술)
  List<Sool> get byGroup =>
      onlyRated ? ratedSools : (onlyFavorites ? filterByIds(all, _favorites.ids) : filterByGroup(all, group));

  /// 내 별점을 매긴 술, 높은 순(칩 숫자 · '내 별점 높은 순' 목록)
  List<Sool> get ratedSools => sortByMyRating(all, _ratings?.ratings ?? const {});

  /// 즐겨찾기한 술 가운데 지금 목록에 있는 것의 수(칩 숫자)
  int get favoriteCount => filterByIds(all, _favorites.ids).length;

  /// 고른 갈래 안에서 검색어에 맞는 술. 검색어도 지도 핀에 반영해 찾은 술의 양조장이 지도에서 바로 보이게 합니다.
  List<Sool> get searched => searchSools(byGroup, query);

  /// 지도에 그릴 핀(고른 갈래 + 검색어)
  List<BreweryPin> get pins => breweriesOf(searched);

  /// 아래 목록에 보여 줄 술(갈래 + 검색어 + 양조장)
  List<Sool> get shown => filterByBrewery(searched, selected);

  int countOf(String? g) => filterByGroup(all, g).length;

  void chooseGroup(String? g) {
    group = g;
    onlyFavorites = false;
    onlyRated = false;
    selected = null; // 갈래를 바꾸면 고른 양조장은 풉니다(그 갈래에 없을 수 있어서)
    notifyListeners();
  }

  void chooseFavorites() {
    group = null;
    onlyFavorites = true;
    onlyRated = false;
    selected = null;
    notifyListeners();
  }

  void chooseRated() {
    group = null;
    onlyFavorites = false;
    onlyRated = true;
    selected = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _favorites.removeListener(notifyListeners);
    _ratings?.removeListener(notifyListeners);
    _language.removeListener(load);
    super.dispose();
  }

  void search(String text) {
    query = text;
    selected = null; // 고른 양조장에 찾는 술이 없을 수 있어서 풉니다
    notifyListeners();
  }

  void select(BreweryPin? pin) {
    selected = pin;
    notifyListeners();
  }
}
