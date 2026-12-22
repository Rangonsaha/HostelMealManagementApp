import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hostel_meal/core/api/api_client.dart';
import 'package:hostel_meal/core/api/api_endpoint.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';

class HostelsRepository {
  HostelsRepository(this._api);

  final ApiClient _api;

  Future<List<HostelSummary>> myHostels() async =>
      readList(await _api.get(ApiEndpoint.hostels), HostelSummary.fromJson);

  Future<HostelDetail> hostel(int hostelId) async =>
      HostelDetail.fromJson(await _api.get(ApiEndpoint.hostel(hostelId)) as Json);

  /// [mealTypeIds] are the meals the hostel serves; they cannot be changed after creation.
  /// Null leaves the choice to the server (every active meal type).
  Future<HostelDetail> create({
    required String name,
    String? address,
    String? phone,
    List<int>? mealTypeIds,
  }) async {
    final data = await _api.post(
      ApiEndpoint.hostels,
      body: {
        'name': name.trim(),
        'address': _blankToNull(address),
        'phone': _blankToNull(phone),
        if (mealTypeIds != null) 'mealTypeIds': mealTypeIds,
      },
    );
    return HostelDetail.fromJson(data as Json);
  }

  /// Full replacement: every field is always sent.
  Future<HostelDetail> update(
    int hostelId, {
    required String name,
    String? address,
    String? phone,
    required bool fixedMealEnabled,
    required double fixedMealQuantity,
  }) async {
    final data = await _api.put(
      ApiEndpoint.hostel(hostelId),
      body: {
        'name': name.trim(),
        'address': _blankToNull(address),
        'phone': _blankToNull(phone),
        'fixedMealEnabled': fixedMealEnabled,
        'fixedMealQuantity': fixedMealQuantity,
      },
    );
    return HostelDetail.fromJson(data as Json);
  }

  Future<JoinResult> join(String code) async =>
      JoinResult.fromJson(await _api.post(ApiEndpoint.joinHostel, body: {'code': code.trim()}) as Json);

  Future<List<HostelMember>> members(int hostelId, {bool includeInactive = false}) async => readList(
    await _api.get(ApiEndpoint.hostelMembers(hostelId), query: {'includeInactive': includeInactive ? 'true' : null}),
    HostelMember.fromJson,
  );

  Future<void> leave(int hostelId) => _api.post(ApiEndpoint.leaveHostel(hostelId));

  /// Admin: full replacement of role and active flag (both always sent).
  Future<HostelMember> updateMember(int hostelId, int userId, {required String role, required bool isActive}) async =>
      HostelMember.fromJson(
        await _api.put(ApiEndpoint.hostelMember(hostelId, userId), body: {'role': role, 'isActive': isActive}) as Json,
      );

  /// Admin: `mealTypeId: null` turns the member's fixed meal off.
  Future<HostelMember> updateFixedMeal(int hostelId, int userId, {int? mealTypeId, double? quantity}) async =>
      HostelMember.fromJson(
        await _api.put(
          ApiEndpoint.memberFixedMeal(hostelId, userId),
          body: {'mealTypeId': mealTypeId, 'quantity': mealTypeId == null ? null : quantity},
        ) as Json,
      );

  Future<List<JoinCode>> joinCodes(int hostelId) async =>
      readList(await _api.get(ApiEndpoint.joinCodes(hostelId)), JoinCode.fromJson);

  Future<JoinCodeCreated> createJoinCode(
    int hostelId, {
    String? label,
    required int maxUses,
    required int lifetimeHours,
  }) async => JoinCodeCreated.fromJson(
    await _api.post(
      ApiEndpoint.joinCodes(hostelId),
      body: {'label': _blankToNull(label), 'maxUses': maxUses, 'lifetimeHours': lifetimeHours},
    ) as Json,
  );

  Future<void> revokeJoinCode(int hostelId, int codeId) => _api.post(ApiEndpoint.revokeJoinCode(hostelId, codeId));

  static String? _blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
}

final hostelsRepositoryProvider = Provider<HostelsRepository>((ref) => HostelsRepository(ref.watch(apiClientProvider)));

/// Hostels where the signed-in user is an active member.
final myHostelsProvider = FutureProvider.autoDispose<List<HostelSummary>>((ref) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(hostelsRepositoryProvider).myHostels();
});

/// One hostel, including the caller's current role (re-read from the server).
final hostelDetailProvider = FutureProvider.autoDispose.family<HostelDetail, int>((ref, hostelId) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(hostelsRepositoryProvider).hostel(hostelId);
});

final hostelMembersProvider = FutureProvider.autoDispose
    .family<List<HostelMember>, ({int hostelId, bool includeInactive})>((ref, args) async {
      ref.watch(currentUserIdProvider);
      return ref.watch(hostelsRepositoryProvider).members(args.hostelId, includeInactive: args.includeInactive);
    });

/// Whether the signed-in user is currently an admin of [hostelId] (false while loading).
final isHostelAdminProvider = Provider.autoDispose.family<bool, int>((ref, hostelId) {
  // `.value` keeps the last known role while the detail refetches, so admin UI doesn't flicker.
  return ref.watch(hostelDetailProvider(hostelId)).value?.isAdmin ?? false;
});

/// Active members of a hostel (for pickers such as "request for" or "payment from").
final activeMembersProvider = FutureProvider.autoDispose.family<List<HostelMember>, int>((ref, hostelId) async {
  final all = await ref.watch(hostelMembersProvider((hostelId: hostelId, includeInactive: false)).future);
  return all.where((m) => m.isActive).toList();
});

final joinCodesProvider = FutureProvider.autoDispose.family<List<JoinCode>, int>((ref, hostelId) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(hostelsRepositoryProvider).joinCodes(hostelId);
});
