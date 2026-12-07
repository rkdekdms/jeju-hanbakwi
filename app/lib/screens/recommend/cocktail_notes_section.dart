import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../cocktail_notes.dart';
import '../../cocktails.dart';
import '../../controllers/cocktail_notes_controller.dart';
import '../../theme.dart';

/// 홈 칵테일 아래: 내가 만들어 본 배합을 적어 두는 노트(웹 CocktailNotes 와 같은 내용).
/// 이 기기에만 저장하고 남에게 보여 주지 않습니다(확인되지 않은 비율을 추천처럼 퍼뜨리지 않으려고).
/// 서버가 꺼져 있으면 술 목록 대신 홈 칵테일의 바탕 술만 고를 수 있게 물러납니다.
class CocktailNotesSection extends StatefulWidget {
  const CocktailNotesSection({super.key});

  @override
  State<CocktailNotesSection> createState() => _CocktailNotesSectionState();
}

class _CocktailNotesSectionState extends State<CocktailNotesSection> {
  // 폼: null = 닫힘, id 가 null 이면 새로 적기, 있으면 고치기
  ({String? id, NoteDraft draft})? _form;

  void _open([CocktailNote? note]) {
    final scope = AppScope.of(context);
    // 바탕 술 목록은 폼을 열 때 한 번 받습니다(실패하면 홈 칵테일 술로 고름).
    if (scope.notes.sools == null) scope.notes.loadSools(scope.api, scope.language.lang);
    setState(() => _form = (id: note?.id, draft: note ?? const NoteDraft()));
  }

  Future<void> _delete(CocktailNotesController notes, CocktailNote n) async {
    final s = context.strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(s.notesDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.notesCancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(s.notesDelete)),
        ],
      ),
    );
    if (ok == true) await notes.remove(n.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final notes = AppScope.of(context).notes;
    return ListenableBuilder(
      listenable: notes,
      builder: (context, _) {
        final form = _form;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(color: AppColors.nightLine, height: 1),
            const SizedBox(height: 24),
            Text(s.notesTitle, style: AppText.section.copyWith(fontSize: 24)),
            const SizedBox(height: 4),
            Text(s.notesLead, style: AppText.lead),
            if (form == null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(onPressed: _open, child: Text(s.notesAdd)),
              ),
            ],
            const SizedBox(height: 16),
            if (form != null) ...[
              _NoteForm(
                key: ValueKey(form.id ?? 'new'),
                initial: form.draft,
                onSave: (draft) => notes.save(draft, id: form.id),
                onDone: () => setState(() => _form = null),
              ),
              const SizedBox(height: 16),
            ],
            if (notes.notes.isEmpty && form == null)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.nightLine),
                  borderRadius: BorderRadius.circular(AppRadius.soft),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(s.notesEmpty, style: AppText.lead),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, c) {
                  const gap = 16.0;
                  final columns = c.maxWidth >= 1000 ? 3 : (c.maxWidth >= 640 ? 2 : 1);
                  final width = (c.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final n in notes.notes)
                        SizedBox(
                          width: width,
                          child: _NoteCard(note: n, onEdit: () => _open(n), onDelete: () => _delete(notes, n)),
                        ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.onEdit, required this.onDelete});
  final CocktailNote note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final n = note;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.notesBadge, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
            const SizedBox(height: 4),
            Text(n.name, style: AppText.section.copyWith(fontSize: 20)),
            Text('${s.cocktailBase} · ${n.soolName}', style: const TextStyle(fontSize: 13, color: AppColors.ash)),
            if (n.rating > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Semantics(
                  label: '${s.notesRating} ${n.rating}/5',
                  excludeSemantics: true,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '★' * n.rating),
                        TextSpan(
                          text: '★' * (5 - n.rating),
                          style: const TextStyle(color: AppColors.nightLine),
                        ),
                      ],
                    ),
                    style: const TextStyle(color: AppColors.amber, fontSize: 16),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              n.ingredients,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.amber, height: 1.5),
            ),
            if (n.memo.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(n.memo, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.ivoryMuted)),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(onPressed: onEdit, child: Text(s.notesEdit)),
                OutlinedButton(onPressed: onDelete, child: Text(s.notesDelete)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 노트 적기 · 고치기 폼. 입력 칸은 이 위젯이 들고, 저장 검사는 컨트롤러(순수 함수)가 합니다.
class _NoteForm extends StatefulWidget {
  const _NoteForm({super.key, required this.initial, required this.onSave, required this.onDone});
  final NoteDraft initial;
  final Future<NoteError?> Function(NoteDraft draft) onSave;
  final VoidCallback onDone;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  late String _soolId = widget.initial.soolId;
  late String _soolName = widget.initial.soolName;
  late int _rating = widget.initial.rating;
  late final _name = TextEditingController(text: widget.initial.name);
  late final _ingredients = TextEditingController(text: widget.initial.ingredients);
  late final _memo = TextEditingController(text: widget.initial.memo);
  NoteError? _error;

  @override
  void dispose() {
    _name.dispose();
    _ingredients.dispose();
    _memo.dispose();
    super.dispose();
  }

  NoteDraft get _draft => NoteDraft(
    soolId: _soolId,
    soolName: _soolName,
    name: _name.text,
    ingredients: _ingredients.text,
    memo: _memo.text,
    rating: _rating,
  );

  Future<void> _save() async {
    final e = await widget.onSave(_draft);
    if (!mounted) return;
    if (e == null) {
      widget.onDone();
    } else {
      setState(() => _error = e);
    }
  }

  // 여러 줄 칸은 알약 모양이 어색해서 카드와 같은 모서리를 씁니다.
  InputDecoration _box(String label, {String? hint}) {
    OutlineInputBorder side(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.soft),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      labelStyle: const TextStyle(color: AppColors.ash),
      border: side(AppColors.nightLine),
      enabledBorder: side(AppColors.nightLine),
      focusedBorder: side(AppColors.amber, 2),
    );
  }

  String _errorText(NoteError e) {
    final s = context.strings;
    return switch (e) {
      NoteError.sool => s.notesErrSool,
      NoteError.name => s.notesErrName,
      NoteError.ingredients => s.notesErrIngredients,
      NoteError.full => s.notesErrFull,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final items = cocktailsOf(s.lang);
    final options = [...noteSoolOptions(AppScope.of(context).notes.sools, items)];
    // 고치는 노트의 술이 지금 목록에 없어도(서버가 꺼짐 등) 선택이 빈칸이 되지 않게 그대로 남깁니다.
    if (_soolId.isNotEmpty && !options.any((o) => o.id == _soolId)) options.insert(0, (id: _soolId, name: _soolName));
    final recipe = _soolId.isEmpty ? null : recipeFor(_soolId, items);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.nightLine),
        borderRadius: BorderRadius.circular(AppRadius.soft),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _soolId.isEmpty ? null : _soolId,
              isExpanded: true,
              dropdownColor: AppColors.nightCard,
              decoration: _box(s.notesSool),
              hint: Text(s.notesSoolPick),
              items: [
                for (final o in options)
                  DropdownMenuItem(
                    value: o.id,
                    child: Text(o.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) => setState(() {
                final o = options.firstWhere((x) => x.id == id);
                _soolId = o.id;
                _soolName = o.name;
              }),
            ),
            if (recipe != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    final d = draftFromRecipe(_draft, recipe);
                    _name.text = d.name;
                    _ingredients.text = d.ingredients;
                  }),
                  child: Text('${s.notesFromRecipe} · ${recipe.name}'),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(controller: _name, maxLength: noteNameMax, decoration: _box(s.notesName)),
            const SizedBox(height: 4),
            TextField(
              controller: _ingredients,
              maxLength: noteTextMax,
              minLines: 3,
              maxLines: 6,
              decoration: _box(s.notesIngredients, hint: s.notesIngredientsHint),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _memo,
              maxLength: noteTextMax,
              minLines: 2,
              maxLines: 4,
              decoration: _box(s.notesMemo),
            ),
            Text(s.notesRating, style: AppText.small),
            Row(
              children: [
                for (var n = 1; n <= 5; n++)
                  IconButton(
                    tooltip: '$n/5',
                    // 같은 별을 다시 누르면 별점을 지웁니다.
                    onPressed: () => setState(() => _rating = _rating == n ? 0 : n),
                    icon: Icon(Icons.star, color: _rating >= n ? AppColors.amber : AppColors.nightLine),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(_errorText(_error!), style: const TextStyle(color: AppColors.amber)),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(onPressed: _save, child: Text(s.notesSave)),
                OutlinedButton(onPressed: widget.onDone, child: Text(s.notesCancel)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
