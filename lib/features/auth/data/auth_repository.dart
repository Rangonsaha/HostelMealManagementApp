import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoint.dart';
import '../../../core/json.dart';
import '../domain/auth_models.dart';

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthResponse> login({required String login, required String password}) async {
    final data = await _api.post(ApiEndpoint.login, body: {'login': login.trim(), 'password': password});
    return AuthResponse.fromJson(data as Json);
  }

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    String? language,
  }) async {
    final data = await _api.post(
      ApiEndpoint.register,
      body: {'name': name.trim(), 'email': email.trim(), 'password': password, 'language': ?language},
    );
    return AuthResponse.fromJson(data as Json);
  }

  Future<UserProfile> verifyEmail(String code) async {
    final data = await _api.post(ApiEndpoint.verifyEmail, body: {'code': code});
    return UserProfile.fromJson(data as Json);
  }

  Future<void> resendVerification({String? language}) async {
    await _api.post(ApiEndpoint.resendVerification, body: {'language': ?language});
  }

  Future<Me> me() async => Me.fromJson(await _api.get(ApiEndpoint.me) as Json);

  Future<UserProfile> updateProfile({required String name, String? phone}) async {
    final data = await _api.put(
      ApiEndpoint.me,
      body: {'name': name.trim(), 'phone': (phone == null || phone.trim().isEmpty) ? null : phone.trim()},
    );
    return UserProfile.fromJson(data as Json);
  }

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    await _api.put(ApiEndpoint.changePassword, body: {'currentPassword': currentPassword, 'newPassword': newPassword});
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));
