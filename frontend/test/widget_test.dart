import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/scheme.dart';
import 'package:frontend/models/user_profile.dart';
import 'package:frontend/models/recommendation.dart';

void main() {
  test('Scheme parses JSON arrays and scheme ID', () {
    final scheme = Scheme.fromJson({
      'schemeId': 3520,
      'schemeName': 'PM-KISAN',
      'state': ['All'],
      'category': '["Agriculture,Rural & Environment"]',
    });
    expect(scheme.schemeId, 3520);
    expect(scheme.schemeName, 'PM-KISAN');
    expect(scheme.state, ['All']);
    expect(scheme.category, ['Agriculture,Rural & Environment']);
  });

  test('Scheme page accepts Spring Data nested metadata', () {
    final page = SchemePage.fromJson({
      'content': [{'schemeId': 7, 'schemeName': 'PMKVY'}],
      'page': {'totalElements': 19, 'totalPages': 2},
    });
    expect(page.content.single.schemeId, 7);
    expect(page.totalElements, 19);
    expect(page.totalPages, 2);
  });

  test('Incomplete profile preserves null values and editable fields', () {
    final profile = UserProfile.fromJson({
      'userId': 1, 'name': 'Test User', 'email': 'test@example.com',
      'age': null, 'familyIncome': 250000,
    });
    expect(profile.age, isNull);
    expect(profile.familyIncome, 250000);
    expect(profile.toUpdateJson()['age'], isNull);
    expect(profile.toUpdateJson().containsKey('email'), isFalse);
  });

  test('Recommendation retains pending conditions and verification flag', () {
    final result = Recommendation.fromJson({
      'schemeId': 7,
      'schemeName': 'PMKVY',
      'status': 'POTENTIAL_MATCH',
      'pendingConditions': ['Official eligibility verification required'],
      'verified': false,
    });
    expect(result.status, 'POTENTIAL_MATCH');
    expect(result.verified, isFalse);
    expect(result.pendingConditions, isNotEmpty);
  });
}
