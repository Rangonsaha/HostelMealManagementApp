import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/features/auth/domain/auth_models.dart';

void main() {
  Map<String, dynamic> base() => {'id': 1, 'name': 'A', 'createdAt': '2026-01-01T00:00:00Z'};

  test('UserProfile.fromJson defaults emailVerified to true', () {
    expect(UserProfile.fromJson(base()).emailVerified, isTrue);
    expect(UserProfile.fromJson({...base(), 'emailVerified': false}).emailVerified, isFalse);
    expect(UserProfile.fromJson({...base(), 'emailVerified': true}).emailVerified, isTrue);
  });
}
