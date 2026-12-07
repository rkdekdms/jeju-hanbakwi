// 관리자 모드(술 고치기 · 숨기기)의 자료 모양과 순수 함수. 웹 web/src/lib/admin.ts 와 같은 규칙입니다.
// 서버 규칙(docs/api.md "관리자")과 같은 검사를 화면에서도 먼저 해서, 보내기 전에 무엇이 틀렸는지 알려 줍니다.

import 'models/sool.dart';

/// 관리자 목록의 술: 보통 술 + 숨김 여부
class AdminSool {
  const AdminSool(this.sool, {required this.hidden});
  final Sool sool;
  final bool hidden;

  factory AdminSool.fromJson(Map<String, dynamic> json) =>
      AdminSool(Sool.fromJson(json), hidden: json['hidden'] as bool? ?? false);
}

/// 입력칸 이름(서버 SoolInput 의 칸 이름과 같음). 화면은 이 차례로 그립니다.
const soolFormFields = [
  'name',
  'kind',
  'abv',
  'volume_ml',
  'brewery',
  'phone',
  'address',
  'homepage',
  'lat',
  'lng',
  'intro',
  'feature',
  'awards',
];

/// 여러 줄로 적는 칸
const soolFormLongFields = {'intro', 'feature', 'awards'};

/// 숫자 칸: (가장 작은 값, 가장 큰 값, 정수만?)
const _ranges = <String, (num, num, bool)>{
  'abv': (0, 100, false),
  'volume_ml': (1, 20000, true),
  'lat': (-90, 90, false),
  'lng': (-180, 180, false),
};

/// 숫자 칸인지(화면이 숫자 자판을 띄울 때 씀)
bool isNumberField(String key) => _ranges.containsKey(key);

/// 새 술의 빈 입력칸
Map<String, String> emptySoolForm() => {for (final f in soolFormFields) f: ''};

String _num(num? n) => n == null ? '' : (n == n.roundToDouble() ? '${n.round()}' : '$n');

/// 고칠 술을 입력칸 값으로. 수상은 한 줄에 하나.
Map<String, String> soolFormFrom(Sool s) => {
  'name': s.name,
  'kind': s.kind,
  'abv': _num(s.abv),
  'volume_ml': _num(s.volumeMl),
  'brewery': s.brewery,
  'phone': s.phone,
  'address': s.address,
  'homepage': s.homepage,
  'lat': _num(s.lat),
  'lng': _num(s.lng),
  'intro': s.intro,
  'feature': s.feature,
  'awards': s.awards.join('\n'),
};

/// 입력칸을 검사해 서버에 보낼 모양으로 바꿉니다. 틀린 칸이 있으면 errors 에 칸마다 까닭, input 은 null.
({Map<String, dynamic>? input, Map<String, String> errors}) parseSoolForm(Map<String, String> form) {
  final errors = <String, String>{};
  String text(String key) => (form[key] ?? '').trim();

  String required(String key, int max) {
    final value = text(key);
    if (value.isEmpty) {
      errors[key] = '꼭 적어 주세요.';
    } else if (value.length > max) {
      errors[key] = '$max자까지예요.';
    }
    return value;
  }

  num? number(String key) {
    final raw = text(key);
    if (raw.isEmpty) return null;
    final (min, max, integer) = _ranges[key]!;
    final value = num.tryParse(raw);
    if (value == null || value < min || value > max || (integer && value != value.roundToDouble())) {
      errors[key] = '$min~$max 사이 ${integer ? '정수' : '숫자'}로 적어 주세요.';
      return null;
    }
    return integer ? value.round() : value;
  }

  final homepage = text('homepage');
  if (homepage.isNotEmpty && !RegExp(r'^https?://\S+$').hasMatch(homepage)) {
    errors['homepage'] = 'http:// 또는 https:// 로 시작해야 해요.';
  }
  final phone = text('phone');
  if (!RegExp(r'^[0-9+\-() ]*$').hasMatch(phone)) errors['phone'] = '숫자와 + - ( ) 만 쓸 수 있어요.';
  final awards = [
    for (final a in (form['awards'] ?? '').split('\n'))
      if (a.trim().isNotEmpty) a.trim(),
  ];
  if (awards.length > 30 || awards.any((a) => a.length > 100)) errors['awards'] = '30줄까지, 한 줄은 100자까지예요.';

  final input = <String, dynamic>{
    'name': required('name', 60),
    'kind': required('kind', 30),
    'brewery': required('brewery', 60),
    'abv': number('abv'),
    'volume_ml': number('volume_ml'),
    'lat': number('lat'),
    'lng': number('lng'),
    'intro': text('intro'),
    'feature': text('feature'),
    'address': text('address'),
    'homepage': homepage,
    'phone': phone,
    'awards': awards,
  };
  return (input: errors.isEmpty ? input : null, errors: errors);
}
