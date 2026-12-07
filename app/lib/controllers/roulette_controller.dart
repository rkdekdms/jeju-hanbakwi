import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/sool.dart';
import '../roulette.dart';
import 'language_controller.dart';
import 'load_status.dart';
import 'safe_notifier.dart';

/// 추천의 "아무거나": 술 목록을 한 번 받아 두고, 뽑으면 카드 속 이름이 넘어가다 멈춰 한 가지가 뽑힙니다.
/// 상태: 불러오는 중 · 오류 · 준비(돌리는 중 / 멈춘 술). 계산은 roulette.dart 가 하고 여기는 시간 흐름만 맡습니다.
class RouletteController extends ChangeNotifier with SafeNotifier {
  RouletteController(
    this._api,
    this._language, {
    Random? random,
    Duration Function(int step) delay = spinDelay,
  }) : _random = random ?? Random(),
       _delay = delay {
    // 룰렛을 한 번이라도 연 뒤에만 언어를 따라 다시 받습니다(안 쓰는 사람은 서버를 부르지 않음).
    _language.addListener(_onLanguage);
  }
  final ApiClient _api;
  final LanguageController _language;
  final Random _random;
  final Duration Function(int step) _delay; // 테스트에서는 0 으로 넣어 바로 멈추게 합니다

  LoadStatus status = LoadStatus.idle;
  String? error;
  List<Sool> items = const [];
  bool spinning = false;
  Sool? shown; // 카드에 보이는 술(도는 동안 계속 바뀜)
  Sool? result; // 멈춘 술
  int _ticket = 0;
  Timer? _timer;

  Future<void> load() async {
    final ticket = ++_ticket;
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final list = await _api.getSools(lang: _language.lang);
      if (isDisposed || ticket != _ticket) return;
      items = list.items;
      // 언어를 바꿔 다시 받으면 뽑힌 술을 새 언어 글로 바꿔 보여 줍니다.
      shown = _same(shown);
      result = _same(result);
      status = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed || ticket != _ticket) return;
      error = e.message;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  void _onLanguage() {
    if (status != LoadStatus.idle) load();
  }

  Sool? _same(Sool? old) {
    if (old == null) return null;
    for (final s in items) {
      if (s.id == old.id) return s;
    }
    return null;
  }

  void spin() {
    if (spinning || items.isEmpty) return;
    final frames = spinFrames(items.length, _random);
    spinning = true;
    result = null;
    void step(int i) {
      shown = items[frames[i]];
      if (i == frames.length - 1) {
        spinning = false;
        result = shown;
        notifyListeners();
        return;
      }
      notifyListeners();
      _timer = Timer(_delay(i), () => step(i + 1));
    }

    step(0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _language.removeListener(_onLanguage);
    super.dispose();
  }
}
