import '../utils/json_utils.dart';

/// Data returned by the scheme catalogue endpoints.
class Scheme {
  final int? schemeId;
  final String schemeName, shortTitle, level, nodalMinistry;
  final String details, benefits, eligibilityCriteria, applicationProcess;
  final List<String> category, state;

  const Scheme({
    this.schemeId,
    this.schemeName = '',
    this.shortTitle = '',
    this.level = '',
    this.nodalMinistry = '',
    this.details = '',
    this.benefits = '',
    this.eligibilityCriteria = '',
    this.applicationProcess = '',
    this.category = const [],
    this.state = const [],
  });

  factory Scheme.fromJson(Json json) => Scheme(
    schemeId: int.tryParse(str(json['schemeId'])),
    schemeName: str(json['schemeName']),
    shortTitle: str(json['shortTitle']),
    level: str(json['level']),
    nodalMinistry: str(json['nodalMinistry']),
    details: str(json['details']),
    benefits: str(json['benefits']),
    eligibilityCriteria: str(json['eligibilityCriteria']),
    applicationProcess: str(json['applicationProcess']),
    category: strings(json['category']),
    state: strings(json['state']),
  );
}

/// Supports Spring Data's ordinary Page response and its nested page metadata.
class SchemePage {
  final List<Scheme> content;
  final int? totalElements, totalPages;
  final bool? last;

  const SchemePage({
    required this.content,
    this.totalElements,
    this.totalPages,
    this.last,
  });

  factory SchemePage.fromJson(Json json) {
    final metadata = json['page'] is Map ? json['page'] as Map : json;
    return SchemePage(
      content: rows(json['content']).map(Scheme.fromJson).toList(),
      totalElements: int.tryParse(str(metadata['totalElements'])),
      totalPages: int.tryParse(str(metadata['totalPages'])),
      last: json['last'] is bool ? json['last'] as bool : null,
    );
  }
}
