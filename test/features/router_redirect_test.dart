import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/features/auth/domain/auth_models.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/presentation/join_hostel_screen.dart';
import 'package:hostel_meal/router.dart';

void main() {
  final signedIn = AuthSignedIn(
    user: UserProfile(id: 1, name: 'A', createdAt: DateTime.utc(2026)),
    expiresAt: DateTime.utc(2100),
  );

  final unverified = AuthSignedIn(
    user: UserProfile(id: 1, name: 'A', createdAt: DateTime.utc(2026), emailVerified: false),
    expiresAt: DateTime.utc(2100),
  );

  group('authRedirect', () {
    test('unverified user is held on the verify screen', () {
      expect(authRedirect(unverified, '/hostels'), '/verify-email');
      expect(authRedirect(unverified, '/splash'), '/verify-email');
      expect(authRedirect(unverified, '/verify-email'), isNull);
      expect(authRedirect(signedIn, '/verify-email'), '/hostels');
    });

    test('restoring or offline always shows the splash', () {
      expect(authRedirect(const AuthRestoring(), '/hostels'), '/splash');
      expect(authRedirect(const AuthRestoring(), '/splash'), isNull);
      expect(authRedirect(const AuthOffline('x'), '/h/1/home'), '/splash');
    });

    test('signed out may only see login and register', () {
      expect(authRedirect(const AuthSignedOut(), '/h/1/home'), '/login');
      expect(authRedirect(const AuthSignedOut(), '/splash'), '/login');
      expect(authRedirect(const AuthSignedOut(), '/login'), isNull);
      expect(authRedirect(const AuthSignedOut(), '/register'), isNull);
    });

    test('signed out may open forgot and reset password', () {
      expect(authRedirect(const AuthSignedOut(), '/forgot-password'), isNull);
      expect(authRedirect(const AuthSignedOut(), '/reset-password?email=x%40y.com'), isNull);
    });

    test('signed in leaves forgot and reset password for the hostel list', () {
      expect(authRedirect(signedIn, '/forgot-password'), '/hostels');
      expect(authRedirect(signedIn, '/reset-password?email=x%40y.com'), '/hostels');
    });

    test('signed in leaves auth screens for the hostel list', () {
      expect(authRedirect(signedIn, '/login'), '/hostels');
      expect(authRedirect(signedIn, '/splash'), '/hostels');
      expect(authRedirect(signedIn, '/h/1/meals'), isNull);
      expect(authRedirect(signedIn, '/hostels/join'), isNull);
    });
  });

  test('joining codes ignore case, dashes and spaces', () {
    expect(normalizeJoinCode(' abcd-efgh ijkl '), 'ABCDEFGHIJKL');
  });
}
