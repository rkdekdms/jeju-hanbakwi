// 내 칵테일 노트 계산(순수 함수). 저장은 controllers/cocktail_notes_controller.dart 가 기기 저장소에 합니다.
// 로그인이 없는 앱이라 즐겨찾기처럼 이 기기에만 둡니다. 남에게 보여 주지 않는 나만의 기록입니다
// (확인되지 않은 배합을 "추천"으로 퍼뜨리지 않으려고). 바탕 술은 우리 목록(공공데이터 40가지)에서만 고릅니다.
// 웹 web/src/lib/cocktailNotes.ts 와 같은 규칙입니다. 한쪽을 고치면 다른 쪽도 고칩니다.
import 'dart:convert';

import 'cocktails.dart';
import 'models/sool.dart';

/// 글자 수 · 개수 한도. 카드가 너무 길어지지 않게 합니다(웹과 같은 값).
const noteNameMax = 30;
const noteTextMax = 300; // 재료 · 메모
const noteCountMax = 50;

/// 입력 칸의 값(아직 저장 전)
class NoteDraft {
  const NoteDraft({
    this.soolId = '',
    this.soolName = '',
    this.name = '',
    this.ingredients = '',
    this.memo = '',
    this.rating = 0,
  });
  final String soolId; // 바탕 술 id(목록의 jeju-0NN)
  final String soolName; // 적을 때의 바탕 술 이름(서버가 꺼져 있어도 카드에 보이도록 함께 저장)
  final String name;
  final String ingredients; // 재료와 비율(줄마다 하나)
  final String memo;
  final int rating; // 내 별점 0~5 (0 = 안 매김)

  NoteDraft copyWith({
    String? soolId,
    String? soolName,
    String? name,
    String? ingredients,
    String? memo,
    int? rating,
  }) => NoteDraft(
    soolId: soolId ?? this.soolId,
    soolName: soolName ?? this.soolName,
    name: name ?? this.name,
    ingredients: ingredients ?? this.ingredients,
    memo: memo ?? this.memo,
    rating: rating ?? this.rating,
  );

  @override
  bool operator ==(Object other) =>
      other is NoteDraft &&
      other.soolId == soolId &&
      other.soolName == soolName &&
      other.name == name &&
      other.ingredients == ingredients &&
      other.memo == memo &&
      other.rating == rating;

  @override
  int get hashCode => Object.hash(soolId, soolName, name, ingredients, memo, rating);
}

/// 저장된 노트
class CocktailNote extends NoteDraft {
  const CocktailNote({
    required this.id,
    required this.createdAt,
    super.soolId,
    super.soolName,
    super.name,
    super.ingredients,
    super.memo,
    super.rating,
  });
  final String id;
  final String createdAt; // 처음 적은 날(ISO)

  /// 웹과 같은 이름의 칸으로 저장합니다.
  Map<String, Object> toJson() => {
    'id': id,
    'soolId': soolId,
    'soolName': soolName,
    'name': name,
    'ingredients': ingredients,
    'memo': memo,
    'rating': rating,
    'createdAt': createdAt,
  };

  @override
  bool operator ==(Object other) =>
      other is CocktailNote && other.id == id && other.createdAt == createdAt && super == other;

  @override
  int get hashCode => Object.hash(id, createdAt, super.hashCode);
}

/// 저장할 수 없는 이유
enum NoteError { sool, name, ingredients, full }

int _clampRating(Object? n) => n is num && n.isFinite ? n.round().clamp(0, 5) : 0;

String _cut(String s, int max) => s.length > max ? s.substring(0, max) : s;

/// 저장된 글을 노트 목록으로. 비었거나 깨진 값 · 모양이 틀린 항목은 버립니다(앱은 계속 동작).
List<CocktailNote> parseNotes(String? raw) {
  if (raw == null || raw.isEmpty) return [];
  try {
    final value = jsonDecode(raw);
    if (value is! List) return [];
    String str(Object? v) => v is String ? v : '';
    return [
      for (final v in value.whereType<Map>())
        CocktailNote(
          id: str(v['id']),
          soolId: str(v['soolId']),
          soolName: str(v['soolName']),
          name: str(v['name']),
          ingredients: str(v['ingredients']),
          memo: str(v['memo']),
          rating: _clampRating(v['rating']),
          createdAt: str(v['createdAt']),
        ),
    ].where((n) => n.id.isNotEmpty && n.soolId.isNotEmpty && n.name.isNotEmpty).toList();
  } on FormatException {
    return [];
  }
}

String encodeNotes(List<CocktailNote> notes) => jsonEncode([for (final n in notes) n.toJson()]);

/// 앞뒤 빈칸을 지우고 한도까지만 남깁니다.
NoteDraft normalizeDraft(NoteDraft d) => NoteDraft(
  soolId: d.soolId.trim(),
  soolName: d.soolName.trim(),
  name: _cut(d.name.trim(), noteNameMax),
  ingredients: _cut(d.ingredients.trim(), noteTextMax),
  memo: _cut(d.memo.trim(), noteTextMax),
  rating: _clampRating(d.rating),
);

/// 꼭 채워야 하는 칸: 바탕 술 · 이름 · 재료. null 이면 저장해도 됩니다.
NoteError? validateDraft(NoteDraft d) {
  final n = normalizeDraft(d);
  if (n.soolId.isEmpty) return NoteError.sool;
  if (n.name.isEmpty) return NoteError.name;
  if (n.ingredients.isEmpty) return NoteError.ingredients;
  return null;
}

/// 저장 결과: notes 가 있으면 새 목록, 없으면 error 가 이유입니다.
typedef SaveResult = ({List<CocktailNote>? notes, NoteError? error});

/// 새로 적거나(id 없음) 고친(id 있음) 노트를 넣은 새 목록. 새 노트는 맨 앞에 둡니다.
SaveResult saveNote(
  List<CocktailNote> notes,
  NoteDraft draft, {
  String? id,
  required String now,
  required String newId,
}) {
  final error = validateDraft(draft);
  if (error != null) return (notes: null, error: error);
  final d = normalizeDraft(draft);
  CocktailNote make(String id, String createdAt) => CocktailNote(
    id: id,
    createdAt: createdAt,
    soolId: d.soolId,
    soolName: d.soolName,
    name: d.name,
    ingredients: d.ingredients,
    memo: d.memo,
    rating: d.rating,
  );
  final old = id == null ? null : notes.where((n) => n.id == id).firstOrNull;
  if (old != null) {
    return (notes: [for (final n in notes) n.id == old.id ? make(old.id, old.createdAt) : n], error: null);
  }
  if (notes.length >= noteCountMax) return (notes: null, error: NoteError.full);
  return (notes: [make(newId, now), ...notes], error: null);
}

List<CocktailNote> removeNote(List<CocktailNote> notes, String id) => notes.where((n) => n.id != id).toList();

/// 그 술로 만드는 홈 칵테일 레시피(있으면). "이 배합에서 시작하기"에 씁니다.
Cocktail? recipeFor(String soolId, List<Cocktail> items) => items.where((c) => c.soolId == soolId).firstOrNull;

/// 기존 레시피를 시작점으로 채운 입력 값(바탕 술은 그대로 두고 이름 · 재료만 채움).
NoteDraft draftFromRecipe(NoteDraft d, Cocktail c) =>
    d.copyWith(name: _cut(c.name, noteNameMax), ingredients: c.ingredients.join('\n'));

/// 바탕 술 고르기 선택지. 서버 목록이 있으면 그것을, 없으면 홈 칵테일의 바탕 술만으로 대신합니다.
List<({String id, String name})> noteSoolOptions(List<Sool>? sools, List<Cocktail> items) {
  if (sools != null && sools.isNotEmpty) return [for (final s in sools) (id: s.id, name: '${s.name} · ${s.brewery}')];
  return [for (final c in items) (id: c.soolId, name: c.soolName)];
}
