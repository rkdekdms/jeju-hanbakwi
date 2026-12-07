// 관리자 모드 > 경험하기 체험(체험하는 곳 넣기 · 고치기)의 자료 모양과 순수 함수. 웹 web/src/lib/adminExperiences.ts 와 같은 규칙입니다.
// 서버 규칙(docs/api.md "관리자: 경험하기 체험")과 같은 검사를 화면에서도 먼저 해서, 보내기 전에 무엇이 틀렸는지 알려 줍니다.

import 'experiences.dart';

/// 관리자 목록의 곳: 보통 곳 + 숨김 여부
class AdminExperience {
  const AdminExperience(this.place, {required this.hidden});
  final ExperiencePlace place;
  final bool hidden;

  factory AdminExperience.fromJson(Map<String, dynamic> json) =>
      AdminExperience(ExperiencePlace.fromJson(json), hidden: json['hidden'] as bool? ?? false);
}

/// 곳 입력칸 이름(서버 ExperienceInput 과 같음). 화면은 이 차례로 그립니다. slug 는 넣을 때만 고칠 수 있습니다.
const experienceFormFields = [
  'slug',
  'name',
  'area',
  'contact',
  'booking',
  'address',
  'homepage',
  'instagram',
  'source',
  'checked',
  'intro',
  'kinds',
];

/// 여러 줄로 적는 칸
const experienceFormLongFields = {'intro', 'kinds'};

/// 프로그램 하나의 입력칸 이름
const programFormFields = ['title', 'what', 'duration', 'price', 'booking', 'contact'];

Map<String, String> emptyProgramForm() => {for (final f in programFormFields) f: ''};

/// 새 곳의 빈 입력칸과 빈 프로그램 하나
({Map<String, String> fields, List<Map<String, String>> programs}) emptyExperienceForm() =>
    (fields: {for (final f in experienceFormFields) f: ''}, programs: [emptyProgramForm()]);

/// 고칠 곳을 입력칸 값으로. 꼬리표는 한 줄에 하나.
({Map<String, String> fields, List<Map<String, String>> programs}) experienceFormFrom(ExperiencePlace p) => (
  fields: {
    'slug': p.slug,
    'name': p.name,
    'area': p.area,
    'contact': p.contact,
    'booking': p.booking,
    'address': p.address,
    'homepage': p.homepage,
    'instagram': p.instagram,
    'source': p.source,
    'checked': p.checked,
    'intro': p.intro,
    'kinds': p.kinds.join('\n'),
  },
  programs: p.programs.isEmpty
      ? [emptyProgramForm()]
      : [
          for (final g in p.programs)
            {
              'title': g.title,
              'what': g.what,
              'duration': g.duration,
              'price': g.price,
              'booking': g.booking,
              'contact': g.contact,
            },
        ],
);

final _url = RegExp(r'^https?://\S+$');
final _phone = RegExp(r'^[0-9+\-() ]*$');
const _phoneError = '숫자와 + - ( ) 만 쓸 수 있어요.';

/// 입력칸을 검사해 서버에 보낼 모양으로 바꿉니다. isNew 면 slug 도 검사해 함께 보냅니다.
/// 틀린 칸이 있으면 errors 에 칸마다 까닭(프로그램은 'programs.0.title'처럼 화면 차례 번호), input 은 null.
({Map<String, dynamic>? input, Map<String, String> errors}) parseExperienceForm(
  Map<String, String> fields,
  List<Map<String, String>> programForms, {
  required bool isNew,
}) {
  final errors = <String, String>{};
  String text(String key) => (fields[key] ?? '').trim();
  String limit(String key, int max) {
    final value = text(key);
    if (value.length > max) errors[key] = '$max자까지예요.';
    return value;
  }

  String url(String key) {
    final value = text(key);
    if (value.isNotEmpty && !_url.hasMatch(value)) errors[key] = 'http:// 또는 https:// 로 시작해야 해요.';
    return value;
  }

  final slug = text('slug');
  if (isNew && !RegExp(r'^[a-z0-9][a-z0-9-]{1,39}$').hasMatch(slug)) {
    errors['slug'] = '영문 소문자 · 숫자 · - 로 2~40자(예: hallim-brewery).';
  }
  final name = limit('name', 60);
  if (name.isEmpty) errors['name'] = '꼭 적어 주세요.';
  final contact = text('contact');
  if (!_phone.hasMatch(contact)) errors['contact'] = _phoneError;
  final checked = text('checked');
  if (checked.isNotEmpty && !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(checked)) {
    errors['checked'] = '2026-12-07 처럼 적어 주세요.';
  }
  final kinds = [
    for (final k in (fields['kinds'] ?? '').split('\n'))
      if (k.trim().isNotEmpty) k.trim(),
  ];
  if (kinds.length > 10 || kinds.any((k) => k.length > 30)) errors['kinds'] = '10줄까지, 한 줄은 30자까지예요.';

  final programs = <Map<String, String>>[];
  for (var i = 0; i < programForms.length; i++) {
    final p = {for (final f in programFormFields) f: (programForms[i][f] ?? '').trim()};
    if (p.values.every((v) => v.isEmpty)) continue; // 모든 칸이 빈 묶음은 실수로 더한 것이라 버립니다.
    if (p['title']!.isEmpty) errors['programs.$i.title'] = '꼭 적어 주세요.';
    if (p['title']!.length > 60) errors['programs.$i.title'] = '60자까지예요.';
    if (!_phone.hasMatch(p['contact']!)) errors['programs.$i.contact'] = _phoneError;
    programs.add(p);
  }
  if (programs.isEmpty) errors['programs'] = '프로그램을 하나 이상 적어 주세요.';
  if (programs.length > 20) errors['programs'] = '프로그램은 20개까지예요.';

  final input = <String, dynamic>{
    if (isNew) 'slug': slug,
    'name': name,
    'area': limit('area', 60),
    'kinds': kinds,
    'intro': limit('intro', 500),
    'address': limit('address', 200),
    'contact': contact,
    'booking': limit('booking', 300),
    'homepage': url('homepage'),
    'instagram': url('instagram'),
    'source': url('source'),
    'checked': checked,
    'programs': programs,
  };
  return (input: errors.isEmpty ? input : null, errors: errors);
}
