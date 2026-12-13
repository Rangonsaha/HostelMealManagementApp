import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A saved login session. The password is never stored.
class StoredSession {
  const StoredSession({required this.accessToken, required this.expiresAt});

  final String accessToken;
  final DateTime expiresAt; // UTC

  bool isExpired(DateTime nowUtc) => !nowUtc.isBefore(expiresAt.subtract(const Duration(seconds: 30)));
}

/// Keeps the access token in the platform's secure storage (Keystore / Keychain).
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'hmm.accessToken';
  static const _expiresKey = 'hmm.expiresAt';

  final FlutterSecureStorage _storage;

  Future<StoredSession?> read() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final expires = await _storage.read(key: _expiresKey);
      if (token == null || token.isEmpty || expires == null) return null;
      final expiresAt = DateTime.tryParse(expires);
      if (expiresAt == null) return null;
      return StoredSession(accessToken: token, expiresAt: expiresAt.toUtc());
    } catch (_) {
      // Corrupt or inaccessible storage: treat as signed out.
      return null;
    }
  }

  Future<void> save(StoredSession session) async {
    await _storage.write(key: _tokenKey, value: session.accessToken);
    await _storage.write(key: _expiresKey, value: session.expiresAt.toUtc().toIso8601String());
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _expiresKey);
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// The access token currently in use (in memory). Null when signed out.
class SessionToken extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? token) => state = token;
}

final sessionTokenProvider = NotifierProvider<SessionToken, String?>(SessionToken.new);
