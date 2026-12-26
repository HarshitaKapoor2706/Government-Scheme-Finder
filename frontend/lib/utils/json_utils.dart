import 'dart:convert';

typedef Json = Map<String, dynamic>;

String str(dynamic value) => value?.toString().trim() ?? '';
List<Json> rows(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Json.from(e)).toList()
    : <Json>[];
List<String> strings(dynamic value) {
  if (value is List) return value.map(str).where((s) => s.isNotEmpty).toList();
  if (value is String && value.trim().startsWith('[')) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) return strings(decoded);
    } catch (_) {}
  }
  return str(value).isEmpty ? [] : [str(value)];
}

String clean(String value) => value.replaceAll('**', '').trim();
