// 관리자 AI 명령의 자료 모양과 순수 함수(웹 lib/adminAi.ts 와 같음). 서버 규칙은 docs/api.md "관리자 AI 명령".

/// AI 가 짠 한 가지 일. [fields] 는 바뀌는(넣는) 칸만, [error] 가 비어 있어야 반영합니다.
class AiAction {
  const AiAction({
    required this.op,
    required this.target,
    required this.label,
    required this.fields,
    required this.error,
  });

  final String op;
  final String target;
  final String label;
  final Map<String, dynamic> fields;
  final String error;

  factory AiAction.fromJson(Map<String, dynamic> json) => AiAction(
    op: json['op'] as String,
    target: (json['target'] as String?) ?? '',
    label: (json['label'] as String?) ?? '',
    fields: Map<String, dynamic>.from((json['fields'] as Map?) ?? const {}),
    error: (json['error'] as String?) ?? '',
  );

  Map<String, dynamic> toJson() => {
    'op': op,
    'target': target,
    'label': label,
    'fields': fields,
    'error': error,
  };
}

class AiPlan {
  const AiPlan({required this.reply, required this.actions});
  final String reply;
  final List<AiAction> actions;

  factory AiPlan.fromJson(Map<String, dynamic> json) => AiPlan(
    reply: (json['reply'] as String?) ?? '',
    actions: [
      for (final a in (json['actions'] as List? ?? const []))
        AiAction.fromJson(a as Map<String, dynamic>),
    ],
  );
}

class AiResult {
  const AiResult({required this.label, required this.ok, required this.detail});
  final String label;
  final bool ok;
  final String detail;

  factory AiResult.fromJson(Map<String, dynamic> json) => AiResult(
    label: json['label'] as String,
    ok: json['ok'] as bool,
    detail: (json['detail'] as String?) ?? '',
  );
}

const _opLabels = {
  'sool_create': '술 넣기',
  'sool_update': '술 고치기',
  'sool_hide': '술 숨기기',
  'sool_restore': '술 되살리기',
  'place_create': '체험 넣기',
  'place_update': '체험 고치기',
  'place_hide': '체험 숨기기',
  'place_restore': '체험 되살리기',
};

String opLabel(String op) => _opLabels[op] ?? op;

/// 바뀌는 칸을 "이름: 값" 줄들로. 긴 글은 80자에서 줄입니다.
List<String> fieldLines(Map<String, dynamic> fields) => [
  for (final e in fields.entries) '${e.key}: ${_short(e.value)}',
];

String _short(Object? value) {
  final text = value is String ? value : value.toString();
  return text.length > 80 ? '${text.substring(0, 80)}…' : text;
}

/// 반영할 수 있는(오류 없는) 일만
List<AiAction> applicable(List<AiAction> actions) => [
  for (final a in actions)
    if (a.error.isEmpty) a,
];
