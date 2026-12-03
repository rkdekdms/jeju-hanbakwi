// web/src/lib/cocktailNotes.test.ts 와 같은 약속을 앱에서 확인합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_lang.dart';
import 'package:jeju_hanbakwi/cocktail_notes.dart';
import 'package:jeju_hanbakwi/cocktails.dart';
import 'package:jeju_hanbakwi/controllers/cocktail_notes_controller.dart';

import 'support.dart';

void main() {
  const draft = NoteDraft(
    soolId: 'jeju-030',
    soolName: '고소리술',
    name: '  나의 토닉  ',
    ingredients: '고소리술 1\n토닉워터 2',
    rating: 4,
  );
  const now = '2026-12-03T00:00:00.000Z';

  test('validateDraft: 바탕 술 · 이름 · 재료는 꼭 채워야 한다(빈칸만 있으면 빈 것)', () {
    expect(validateDraft(const NoteDraft()), NoteError.sool);
    expect(validateDraft(draft.copyWith(name: '   ')), NoteError.name);
    expect(validateDraft(draft.copyWith(ingredients: '\n ')), NoteError.ingredients);
    expect(validateDraft(draft), isNull);
  });

  test('saveNote: 새 노트는 빈칸을 지워 맨 앞에, 한도보다 긴 글은 자른다', () {
    final first = saveNote([], draft, now: now, newId: 'n1').notes!;
    expect(first.single.id, 'n1');
    expect(first.single.name, '나의 토닉');
    expect(first.single.createdAt, now);
    final long = saveNote(
      [],
      draft.copyWith(memo: '가' * 500),
      now: now,
      newId: 'n2',
    ).notes!;
    expect(long.single.memo, hasLength(noteTextMax));
  });

  test('saveNote: id 를 주면 그 노트만 고치고 처음 적은 날은 그대로, 별점은 0~5', () {
    final a = saveNote([], draft, now: now, newId: 'n1').notes!;
    final b = saveNote(
      a,
      draft.copyWith(name: '고친 이름', rating: 9),
      id: 'n1',
      now: 'later',
      newId: 'x',
    ).notes!;
    expect(b.single.id, 'n1');
    expect(b.single.createdAt, now);
    expect(b.single.name, '고친 이름');
    expect(b.single.rating, 5);
  });

  test('saveNote: 빈 칸이 있거나 50개가 차면 저장하지 않는다 / removeNote', () {
    expect(
      saveNote(
        [],
        draft.copyWith(soolId: ''),
        now: now,
        newId: 'n',
      ).error,
      NoteError.sool,
    );
    final full = [
      for (var i = 0; i < noteCountMax; i++) CocktailNote(id: 'n$i', createdAt: '', soolId: 's', name: 'x'),
    ];
    expect(saveNote(full, draft, now: now, newId: 'new').error, NoteError.full);
    expect(removeNote(full, 'n0'), hasLength(noteCountMax - 1));
  });

  test('parseNotes: 비었거나 깨진 값은 빈 목록, 모양이 틀린 항목은 버린다 / encodeNotes 와 왕복', () {
    expect(parseNotes(null), isEmpty);
    expect(parseNotes('{깨짐'), isEmpty);
    expect(parseNotes('{"a":1}'), isEmpty);
    final parsed = parseNotes('[{"id":"a","soolId":"jeju-030","name":"이름","rating":7},{"id":"b"},"글",null]');
    expect(parsed, [const CocktailNote(id: 'a', createdAt: '', soolId: 'jeju-030', name: '이름', rating: 5)]);
    final saved = saveNote([], draft, now: now, newId: 'n1').notes!;
    expect(parseNotes(encodeNotes(saved)), saved);
  });

  test('레시피를 시작점으로: 그 술의 홈 칵테일이 있으면 이름 · 재료를 채우고, 없으면 null', () {
    final c = recipeFor('jeju-030', cocktails)!;
    expect(c.name, '고소리 토닉');
    final d = draftFromRecipe(draft, c);
    expect(d.soolId, 'jeju-030');
    expect(d.name, '고소리 토닉');
    expect(d.ingredients, c.ingredients.join('\n'));
    expect(recipeFor('jeju-001', cocktails), isNull);
  });

  test('noteSoolOptions: 서버 목록이 있으면 그 목록, 없으면 홈 칵테일의 바탕 술로', () {
    expect(noteSoolOptions([sool('jeju-001', '약주')], cocktails).single, (id: 'jeju-001', name: 'jeju-001 · 양조장'));
    expect(noteSoolOptions(null, cocktails), hasLength(cocktails.length));
    expect(noteSoolOptions([], cocktails).first, (id: cocktails.first.soolId, name: cocktails.first.soolName));
  });
  group('CocktailNotesController', () {
    test('불러오기 · 저장 · 고치기 · 지우기가 저장소에 남는다', () async {
      final storage = MemoryNoteStorage();
      var i = 0;
      final c = CocktailNotesController(storage, newId: () => 'id${i++}', now: () => now);
      await c.load();
      expect(c.notes, isEmpty);
      expect(await c.save(draft.copyWith(name: '')), NoteError.name);
      expect(await c.save(draft), isNull);
      expect(await c.save(draft.copyWith(name: '고침')), isNull);
      expect(c.notes.map((n) => n.id), ['id2', 'id1']);
      await c.save(draft.copyWith(name: '바꿈'), id: 'id1');
      final again = CocktailNotesController(storage);
      await again.load();
      expect(again.notes.map((n) => n.name), ['고침', '바꿈']);
      await again.remove('id2');
      expect(parseNotes(await storage.read()).single.id, 'id1');
    });

    test('서버가 꺼져 있으면 술 목록은 null 그대로(홈 칵테일 술로 고름)', () async {
      final c = CocktailNotesController(MemoryNoteStorage());
      await c.loadSools(FakeApi(fail: true), AppLang.ko);
      expect(c.sools, isNull);
      await c.loadSools(FakeApi(), AppLang.ko);
      expect(c.sools, isNotEmpty);
    });
  });
}
