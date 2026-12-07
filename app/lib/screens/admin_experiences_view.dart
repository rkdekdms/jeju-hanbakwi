import 'package:flutter/material.dart';

import '../admin_experience_form.dart';
import '../brand.dart';
import '../controllers/admin_experiences_controller.dart';
import '../controllers/load_status.dart';
import '../theme.dart';
import '../widgets/night_chip.dart';
import '../widgets/state_views.dart';

/// 관리자 모드 > 경험하기 체험 목록 칸(AdminScreen 의 "경험하기 체험" 탭). 웹 AdminExperiences.tsx 와 같은 차례입니다.
/// 찾기 · 숨김 거르기 · 목록(고치기 · 숨기기/되살리기). 고치기 화면은 [onEdit] 로 AdminScreen 이 엽니다.
List<Widget> adminExperienceChildren({
  required AdminExperiencesController c,
  required TextEditingController q,
  required void Function(AdminExperience item) onEdit,
  required void Function(AdminExperience item) onToggleHidden,
}) => [
  TextField(
    controller: q,
    textInputAction: TextInputAction.search,
    onSubmitted: (text) => c.search(text, c.status),
    decoration: InputDecoration(
      hintText: AdminExperienceText.searchPlaceholder,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: IconButton(
        tooltip: '찾기',
        icon: const Icon(Icons.arrow_forward),
        onPressed: () => c.search(q.text, c.status),
      ),
    ),
  ),
  const SizedBox(height: 12),
  Wrap(
    spacing: 8,
    children: [
      for (final entry in AdminExperienceText.statuses.entries)
        NightChip(label: entry.value, selected: c.status == entry.key, onTap: () => c.search(q.text, entry.key)),
    ],
  ),
  const SizedBox(height: 16),
  ...switch (c.listStatus) {
    LoadStatus.loading || LoadStatus.idle => [const LoadingBox(message: AdminText.loading)],
    LoadStatus.error => [ErrorBox(message: c.listError ?? '', onRetry: c.reload)],
    LoadStatus.ready when c.items.isEmpty => [const NoticeBox(message: AdminExperienceText.empty)],
    LoadStatus.ready => [
      Text(AdminExperienceText.count(c.items.length, c.total), style: AppText.small),
      const SizedBox(height: 8),
      for (final item in c.items) _Row(item, onEdit: onEdit, onToggleHidden: onToggleHidden),
      MoreButton(
        hasMore: c.hasMore,
        loading: c.moreLoading,
        error: c.moreError,
        onMore: c.loadMore,
        label: AdminText.more,
        loadingLabel: AdminText.moreLoading,
      ),
    ],
  },
];

class _Row extends StatelessWidget {
  const _Row(this.item, {required this.onEdit, required this.onToggleHidden});
  final AdminExperience item;
  final void Function(AdminExperience item) onEdit;
  final void Function(AdminExperience item) onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final p = item.place;
    return Opacity(
      opacity: item.hidden ? 0.6 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.nightLine),
          borderRadius: BorderRadius.circular(AppRadius.soft),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: p.name,
                      children: [
                        if (item.hidden)
                          const TextSpan(
                            text: '  ${AdminText.hiddenBadge}',
                            style: TextStyle(fontSize: 12, color: AppColors.amber),
                          ),
                      ],
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ivory),
                  ),
                  Text(
                    [
                      p.slug,
                      p.area,
                      AdminExperienceText.programs(p.programs.length),
                    ].where((t) => t.isNotEmpty).join(' · '),
                    style: AppText.small,
                  ),
                ],
              ),
            ),
            TextButton(onPressed: () => onEdit(item), child: const Text(AdminText.edit)),
            TextButton(
              onPressed: () => onToggleHidden(item),
              child: Text(item.hidden ? AdminText.restore : AdminText.hide),
            ),
          ],
        ),
      ),
    );
  }
}

/// 체험하는 곳 넣기 · 고치기 화면. 입력 검사(parseExperienceForm)를 통과하면 [onSave] 로 보내고, 성공하면 닫으며 true 를 돌려줍니다.
class AdminExperienceEditScreen extends StatefulWidget {
  const AdminExperienceEditScreen({
    super.key,
    required this.title,
    required this.isNew,
    required this.fields,
    required this.programs,
    required this.onSave,
  });
  final String title;
  final bool isNew;
  final Map<String, String> fields;
  final List<Map<String, String>> programs;

  /// 서버에 저장. 성공하면 null, 실패하면 오류 글.
  final Future<String?> Function(Map<String, dynamic> input) onSave;

  @override
  State<AdminExperienceEditScreen> createState() => _AdminExperienceEditScreenState();
}

class _AdminExperienceEditScreenState extends State<AdminExperienceEditScreen> {
  late final Map<String, TextEditingController> _fields = {
    for (final f in experienceFormFields) f: TextEditingController(text: widget.fields[f] ?? ''),
  };
  late final List<Map<String, TextEditingController>> _programs = [
    for (final p in widget.programs) _programControllers(p),
  ];
  Map<String, String> _errors = const {};
  String? _serverError;
  bool _saving = false;

  static Map<String, TextEditingController> _programControllers(Map<String, String> values) => {
    for (final f in programFormFields) f: TextEditingController(text: values[f] ?? ''),
  };

  void _dispose(Map<String, TextEditingController> group) {
    for (final c in group.values) {
      c.dispose();
    }
  }

  @override
  void dispose() {
    _dispose(_fields);
    _programs.forEach(_dispose);
    super.dispose();
  }

  Future<void> _save() async {
    final result = parseExperienceForm(
      {for (final e in _fields.entries) e.key: e.value.text},
      [
        for (final g in _programs) {for (final e in g.entries) e.key: e.value.text},
      ],
      isNew: widget.isNew,
    );
    setState(() => _errors = result.errors);
    final input = result.input;
    if (input == null) return;
    setState(() {
      _saving = true;
      _serverError = null;
    });
    final error = await widget.onSave(input);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _saving = false;
      _serverError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final key in experienceFormFields)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  key: ValueKey('exp-$key'),
                  controller: _fields[key],
                  enabled: key != 'slug' || widget.isNew,
                  minLines: experienceFormLongFields.contains(key) ? 2 : 1,
                  maxLines: experienceFormLongFields.contains(key) ? 6 : 1,
                  decoration: InputDecoration(labelText: AdminExperienceText.fields[key], errorText: _errors[key]),
                ),
              ),
            const SizedBox(height: 8),
            Text(AdminExperienceText.programsTitle, style: AppText.section),
            if (_errors['programs'] != null) Text(_errors['programs']!, style: const TextStyle(color: AppColors.amber)),
            const SizedBox(height: 8),
            for (var i = 0; i < _programs.length; i++) _programBox(i),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _programs.length >= 20
                    ? null
                    : () => setState(() => _programs.add(_programControllers(emptyProgramForm()))),
                icon: const Icon(Icons.add),
                label: const Text(AdminExperienceText.addProgram),
              ),
            ),
            const SizedBox(height: 8),
            const Text(AdminExperienceText.englishNote, style: AppText.small),
            if (_serverError != null) ...[
              const SizedBox(height: 12),
              Text(_serverError!, style: const TextStyle(color: AppColors.amber)),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: _saving ? null : _save, child: const Text(AdminText.save)),
          ],
        ),
      ),
    );
  }

  Widget _programBox(int i) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.nightLine),
        borderRadius: BorderRadius.circular(AppRadius.soft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AdminExperienceText.programLabel(i + 1),
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.amber),
                ),
              ),
              if (_programs.length > 1)
                TextButton(
                  onPressed: () => setState(() => _dispose(_programs.removeAt(i))),
                  child: const Text(AdminExperienceText.removeProgram),
                ),
            ],
          ),
          for (final key in programFormFields)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                key: ValueKey('exp-p$i-$key'),
                controller: _programs[i][key],
                decoration: InputDecoration(
                  labelText: AdminExperienceText.programFields[key],
                  errorText: _errors['programs.$i.$key'],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
