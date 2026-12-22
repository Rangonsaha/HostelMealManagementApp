import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/core/api/api_client.dart';
import 'package:hostel_meal/core/api/api_endpoint.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/features/auth/domain/auth_models.dart';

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
      body: {'name': name.trim(), 'email': email.trim(), 'password': password, if (language != null) 'language': language},
    );
    return AuthResponse.fromJson(data as Json);
  }

  Future<UserProfile> verifyEmail(String code) async {
    final data = await _api.post(ApiEndpoint.verifyEmail, body: {'code': code});
    return UserProfile.fromJson(data as Json);
  }

  Future<void> resendVerification({String? language}) async {
    await _api.post(ApiEndpoint.resendVerification, body: {if (language != null) 'language': language});
  }

  /// Always succeeds for a valid email (the server never reveals whether an account exists).
  Future<void> forgotPassword({required String email, String? language}) async {
    await _api.post(ApiEndpoint.forgotPassword, body: {'email': email.trim(), if (language != null) 'language': language});
  }

  Future<AuthResponse> resetPassword({required String email, required String code, required String newPassword}) async {
    final data = await _api.post(
      ApiEndpoint.resetPassword,
      body: {'email': email.trim(), 'code': code, 'newPassword': newPassword},
    );
    return AuthResponse.fromJson(data as Json);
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
