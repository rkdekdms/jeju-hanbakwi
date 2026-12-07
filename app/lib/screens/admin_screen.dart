import 'package:flutter/material.dart';

import '../admin_experience_form.dart';
import '../admin_form.dart';
import '../app_scope.dart';
import '../brand.dart';
import '../controllers/admin_ai_controller.dart';
import '../controllers/admin_controller.dart';
import '../controllers/admin_experiences_controller.dart';
import '../controllers/load_status.dart';
import '../sool_utils.dart';
import '../theme.dart';
import '../widgets/night_chip.dart';
import '../widgets/state_views.dart';
import 'admin_ai_view.dart';
import 'admin_experiences_view.dart';

/// 관리자 모드: 비밀번호 → [술 | 경험하기 체험] 탭 → 찾기 · 숨김 거르기 → 넣기 · 고치기 · 숨기기 · 되살리기. 정보(ⓘ) 창의 "관리자"로 엽니다.
/// 웹 AdminSools.tsx 와 같은 차례이고, 저장하는 일은 서버(/admin/…)가 합니다.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  AdminController? _admin;
  AdminExperiencesController? _experiences;
  AdminAiController? _ai;
  final _password = TextEditingController();
  final _q = TextEditingController();
  final _expQ = TextEditingController();
  final _aiText = TextEditingController();
  String _tab = 'sools'; // sools · experiences · ai

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final api = AppScope.of(context).api;
    _admin ??= AdminController(api);
    _experiences ??= AdminExperiencesController(api, _admin!);
    _ai ??= AdminAiController(api, _admin!);
  }

  @override
  void dispose() {
    _ai?.dispose();
    _aiText.dispose();
    _experiences?.dispose();
    _expQ.dispose();
    _admin?.dispose();
    _password.dispose();
    _q.dispose();
    super.dispose();
  }

  Future<void> _openEditor(AdminSool? target) async {
    final admin = _admin!;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminEditScreen(
          title: target == null ? AdminText.add : AdminText.formEdit(target.sool.name),
          initial: target == null ? emptySoolForm() : soolFormFrom(target.sool),
          onSave: (input) => admin.save(input, id: target?.sool.id),
        ),
      ),
    );
    if (saved == true && mounted) _toast(AdminText.saved);
  }

  Future<void> _toggleHidden(AdminSool item) async {
    if (!item.hidden) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(AdminText.confirmHide(item.sool.name)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AdminText.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(AdminText.hide)),
          ],
        ),
      );
      if (ok != true) return;
    }
    final error = await _admin!.setHidden(item.sool.id, hidden: !item.hidden);
    if (error != null && mounted) _toast(error);
  }

  void _selectTab(String tab) {
    setState(() => _tab = tab);
    // 체험 탭은 처음 열 때 불러옵니다.
    final exp = _experiences!;
    if (tab == 'experiences' && exp.listStatus == LoadStatus.idle) exp.search('', 'all');
  }

  Future<void> _openExperienceEditor(AdminExperience? target) async {
    final exp = _experiences!;
    final form = target == null ? emptyExperienceForm() : experienceFormFrom(target.place);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminExperienceEditScreen(
          title: target == null ? AdminExperienceText.add : AdminExperienceText.formEdit(target.place.name),
          isNew: target == null,
          fields: form.fields,
          programs: form.programs,
          onSave: (input) => exp.save(input, slug: target?.place.slug),
        ),
      ),
    );
    if (saved == true && mounted) _toast(AdminText.saved);
  }

  Future<void> _toggleExperienceHidden(AdminExperience item) async {
    if (!item.hidden) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(AdminExperienceText.confirmHide(item.place.name)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AdminText.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(AdminText.hide)),
          ],
        ),
      );
      if (ok != true) return;
    }
    final error = await _experiences!.setHidden(item.place.slug, hidden: !item.hidden);
    if (error != null && mounted) _toast(error);
  }

  void _toast(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final admin = _admin!;
    return ListenableBuilder(
      listenable: Listenable.merge([admin, _experiences, _ai]),
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text(AdminText.title),
          actions: [if (admin.loggedIn) TextButton(onPressed: admin.logout, child: const Text(AdminText.logout))],
        ),
        floatingActionButton: admin.loggedIn && _tab != 'ai'
            ? FloatingActionButton.extended(
                onPressed: () => _tab == 'sools' ? _openEditor(null) : _openExperienceEditor(null),
                icon: const Icon(Icons.add),
                label: Text(_tab == 'sools' ? AdminText.add : AdminExperienceText.add),
              )
            : null,
        body: SafeArea(child: admin.loggedIn ? _list(admin) : _login(admin)),
      ),
    );
  }

  Widget _login(AdminController admin) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(AdminText.lead, style: AppText.lead),
        const SizedBox(height: 24),
        TextField(
          controller: _password,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          onSubmitted: admin.login,
          decoration: const InputDecoration(labelText: AdminText.passwordLabel),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: admin.checking ? null : () => admin.login(_password.text),
          child: const Text(AdminText.enter),
        ),
        if (admin.loginError != null) ...[
          const SizedBox(height: 12),
          Text(admin.loginError!, style: const TextStyle(color: AppColors.amber)),
        ],
      ],
    );
  }

  Widget _list(AdminController admin) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final entry in AdminText.tabs.entries)
              NightChip(label: entry.value, selected: _tab == entry.key, onTap: () => _selectTab(entry.key)),
          ],
        ),
        const SizedBox(height: 16),
        if (_tab == 'ai')
          ...adminAiChildren(c: _ai!, text: _aiText)
        else if (_tab == 'experiences')
          ...adminExperienceChildren(
            c: _experiences!,
            q: _expQ,
            onEdit: _openExperienceEditor,
            onToggleHidden: _toggleExperienceHidden,
          )
        else
          ..._soolChildren(admin),
      ],
    );
  }

  List<Widget> _soolChildren(AdminController admin) => [
    TextField(
      controller: _q,
      textInputAction: TextInputAction.search,
      onSubmitted: (q) => admin.search(q, admin.status),
      decoration: InputDecoration(
        hintText: AdminText.searchPlaceholder,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: '찾기',
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => admin.search(_q.text, admin.status),
        ),
      ),
    ),
    const SizedBox(height: 12),
    Wrap(
      spacing: 8,
      children: [
        for (final entry in AdminText.statuses.entries)
          NightChip(
            label: entry.value,
            selected: admin.status == entry.key,
            onTap: () => admin.search(_q.text, entry.key),
          ),
      ],
    ),
    const SizedBox(height: 16),
    ...switch (admin.listStatus) {
      LoadStatus.loading || LoadStatus.idle => [const LoadingBox(message: AdminText.loading)],
      LoadStatus.error => [ErrorBox(message: admin.listError ?? '', onRetry: admin.reload)],
      LoadStatus.ready when admin.items.isEmpty => [const NoticeBox(message: AdminText.empty)],
      LoadStatus.ready => [
        Text(AdminText.count(admin.items.length, admin.total), style: AppText.small),
        const SizedBox(height: 8),
        for (final item in admin.items) _row(item),
        MoreButton(
          hasMore: admin.hasMore,
          loading: admin.moreLoading,
          error: admin.moreError,
          onMore: admin.loadMore,
          label: AdminText.more,
          loadingLabel: AdminText.moreLoading,
        ),
      ],
    },
  ];

  Widget _row(AdminSool item) {
    final s = item.sool;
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
                      text: s.name,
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
                    [s.id, s.kind, formatSpec(s.abv, s.volumeMl), s.brewery].where((t) => t.isNotEmpty).join(' · '),
                    style: AppText.small,
                  ),
                ],
              ),
            ),
            TextButton(onPressed: () => _openEditor(item), child: const Text(AdminText.edit)),
            TextButton(
              onPressed: () => _toggleHidden(item),
              child: Text(item.hidden ? AdminText.restore : AdminText.hide),
            ),
          ],
        ),
      ),
    );
  }
}

/// 술 넣기 · 고치기 화면. 입력 검사(parseSoolForm)를 통과하면 [onSave] 로 보내고, 성공하면 닫으며 true 를 돌려줍니다.
class AdminEditScreen extends StatefulWidget {
  const AdminEditScreen({super.key, required this.title, required this.initial, required this.onSave});
  final String title;
  final Map<String, String> initial;

  /// 서버에 저장. 성공하면 null, 실패하면 오류 글.
  final Future<String?> Function(Map<String, dynamic> input) onSave;

  @override
  State<AdminEditScreen> createState() => _AdminEditScreenState();
}

class _AdminEditScreenState extends State<AdminEditScreen> {
  late final Map<String, TextEditingController> _fields = {
    for (final f in soolFormFields) f: TextEditingController(text: widget.initial[f] ?? ''),
  };
  Map<String, String> _errors = const {};
  String? _serverError;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final result = parseSoolForm({for (final e in _fields.entries) e.key: e.value.text});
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
            for (final key in soolFormFields)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  key: ValueKey('sool-$key'),
                  controller: _fields[key],
                  minLines: soolFormLongFields.contains(key) ? 3 : 1,
                  maxLines: soolFormLongFields.contains(key) ? 8 : 1,
                  keyboardType: isNumberField(key)
                      ? const TextInputType.numberWithOptions(decimal: true, signed: true)
                      : null,
                  decoration: InputDecoration(labelText: AdminText.fields[key], errorText: _errors[key]),
                ),
              ),
            const Text(AdminText.englishNote, style: AppText.small),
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
}
