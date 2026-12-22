import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/core/api/api_client.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/auth/token_storage.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/auth/data/auth_repository.dart';
import 'package:hostel_meal/features/auth/domain/auth_models.dart';

sealed class AuthState {
  const AuthState();
}

/// Reading the saved session at start-up.
class AuthRestoring extends AuthState {
  const AuthRestoring();
}

/// A saved session exists but the server could not be reached to check it.
class AuthOffline extends AuthState {
  const AuthOffline(this.message);
  final String message;
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.message});

  /// Optional notice for the login screen, e.g. "Your session expired".
  final String? message;
}

class AuthSignedIn extends AuthState {
  const AuthSignedIn({required this.user, required this.expiresAt});
  final UserProfile user;
  final DateTime expiresAt; // UTC
}

class AuthController extends Notifier<AuthState> {
  static String get sessionExpiredMessage => currentL10n().sessionExpired;

  Timer? _expiryTimer;

  AuthRepository get _repo => ref.read(authRepositoryProvider);
  TokenStorage get _storage => ref.read(tokenStorageProvider);

  @override
  AuthState build() {
    ref.read(unauthorizedCallbackProvider).handler = sessionExpired;
    ref.onDispose(() => _expiryTimer?.cancel());
    Future.microtask(restore);
    return const AuthRestoring();
  }

  /// Restores a saved session: the token must be unexpired and accepted by `/api/auth/me`.
  Future<void> restore() async {
    state = const AuthRestoring();
    final saved = await _storage.read();
    if (saved == null || saved.isExpired(DateTime.now().toUtc())) {
      await _clear();
      state = const AuthSignedOut();
      return;
    }
    ref.read(sessionTokenProvider.notifier).set(saved.accessToken);
    try {
      final me = await _repo.me();
      _signedIn(me.user, saved.expiresAt);
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.network || e.kind == ApiErrorKind.server || e.kind == ApiErrorKind.unavailable) {
        state = AuthOffline(e.userMessage);
      } else {
        await _clear();
        state = AuthSignedOut(message: sessionExpiredMessage);
      }
    }
  }

  /// Throws [ApiException] on failure so the form can show it.
  Future<void> login({required String login, required String password}) async {
    final auth = await _repo.login(login: login, password: password);
    await _accept(auth);
  }

  /// Throws [ApiException] on failure so the form can show field errors.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? language,
  }) async {
    final auth = await _repo.register(name: name, email: email, password: password, language: language);
    await _accept(auth);
  }

  /// Forgot password, step 2. Throws [ApiException] on failure; on success the user is signed in.
  Future<void> resetPassword({required String email, required String code, required String newPassword}) async {
    final auth = await _repo.resetPassword(email: email, code: code, newPassword: newPassword);
    await _accept(auth);
  }

  /// Throws [ApiException] on failure. On success the profile becomes verified and the router moves on.
  Future<void> verifyEmail(String code) async {
    final profile = await _repo.verifyEmail(code);
    updateUser(profile);
  }

  /// Throws [ApiException] on failure.
  Future<void> resendVerification({String? language}) => _repo.resendVerification(language: language);

  /// Updates the profile shown in the app after `PUT /api/auth/me`.
  void updateUser(UserProfile user) {
    final s = state;
    if (s is AuthSignedIn) state = AuthSignedIn(user: user, expiresAt: s.expiresAt);
  }

  Future<void> logout() async {
    await _clear();
    state = const AuthSignedOut();
  }

  /// Called on any 401 for an authenticated request, and when the token's lifetime ends.
  void sessionExpired() {
    if (state is! AuthSignedIn && state is! AuthOffline) return;
    _clear();
    state = AuthSignedOut(message: sessionExpiredMessage);
  }

  Future<void> _accept(AuthResponse auth) async {
    await _storage.save(StoredSession(accessToken: auth.accessToken, expiresAt: auth.expiresAt));
    ref.read(sessionTokenProvider.notifier).set(auth.accessToken);
    _signedIn(auth.user, auth.expiresAt);
  }

  void _signedIn(UserProfile user, DateTime expiresAt) {
    _expiryTimer?.cancel();
    final remaining = expiresAt.difference(DateTime.now().toUtc());
    _expiryTimer = Timer(remaining.isNegative ? Duration.zero : remaining, sessionExpired);
    state = AuthSignedIn(user: user, expiresAt: expiresAt);
  }

  Future<void> _clear() async {
    _expiryTimer?.cancel();
    _expiryTimer = null;
    ref.read(sessionTokenProvider.notifier).set(null);
    await _storage.clear();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

/// The signed-in user's id, or null. Data providers watch this so they reset on logout or user change.
final currentUserIdProvider = Provider<int?>((ref) {
  final s = ref.watch(authControllerProvider);
  return s is AuthSignedIn ? s.user.id : null;
});
