import '../utils/json_utils.dart';

/// Profile values are nullable because a new account has no eligibility details.
class UserProfile {
  final int? userId, age;
  final String name, email;
  final String? gender, state, occupation, socialCategory;
  final num? annualIncome, familyIncome;

  const UserProfile({
    this.userId,
    this.name = '',
    this.email = '',
    this.age,
    this.gender,
    this.state,
    this.occupation,
    this.socialCategory,
    this.annualIncome,
    this.familyIncome,
  });

  static String? _optional(dynamic value) {
    final text = str(value);
    return text.isEmpty ? null : text;
  }

  factory UserProfile.fromJson(Json json) => UserProfile(
    userId: int.tryParse(str(json['userId'])),
    name: str(json['name']),
    email: str(json['email']),
    age: int.tryParse(str(json['age'])),
    gender: _optional(json['gender']),
    state: _optional(json['state']),
    occupation: _optional(json['occupation']),
    socialCategory: _optional(json['socialCategory']),
    annualIncome: num.tryParse(str(json['annualIncome'])),
    familyIncome: num.tryParse(str(json['familyIncome'])),
  );

  /// Only editable profile fields are sent in the PUT request.
  Json toUpdateJson() => {
    'age': age,
    'gender': gender,
    'state': state,
    'annualIncome': annualIncome,
    'familyIncome': familyIncome,
    'occupation': occupation,
    'socialCategory': socialCategory,
  };
}
