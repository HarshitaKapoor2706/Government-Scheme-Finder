import '../utils/json_utils.dart';

/// An explanation produced by the backend's rule-based eligibility engine.
class Recommendation {
  final int? schemeId;
  final String schemeName, status, additionalConditions, officialLink;
  final bool verified;
  final List<String> matchedConditions, unmatchedConditions, pendingConditions;

  const Recommendation({
    this.schemeId,
    this.schemeName = '',
    this.status = '',
    this.additionalConditions = '',
    this.officialLink = '',
    this.verified = false,
    this.matchedConditions = const [],
    this.unmatchedConditions = const [],
    this.pendingConditions = const [],
  });

  factory Recommendation.fromJson(Json json) => Recommendation(
    schemeId: int.tryParse(str(json['schemeId'])),
    schemeName: str(json['schemeName']),
    status: str(json['status']),
    additionalConditions: str(json['additionalConditions']),
    officialLink: str(json['officialLink']),
    verified: json['verified'] == true,
    matchedConditions: strings(json['matchedConditions']),
    unmatchedConditions: strings(json['unmatchedConditions']),
    pendingConditions: strings(json['pendingConditions']),
  );
}
