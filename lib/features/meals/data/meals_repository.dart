import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoint.dart';
import '../../../core/enums.dart';
import '../../../core/json.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/meal_models.dart';

class MealsRepository {
  MealsRepository(this._api);

  final ApiClient _api;

  Future<List<MealRequest>> requests(
    int hostelId, {
    required DateTime from,
    required DateTime to,
    int? userId,
    MealRequestStatus? status,
  }) async => readList(
    await _api.get(
      ApiEndpoint.mealRequests(hostelId),
      query: {'from': formatApiDate(from), 'to': formatApiDate(to), 'userId': userId, 'status': status?.name},
    ),
    MealRequest.fromJson,
  );

  Future<MealRequest> create(
    int hostelId, {
    required int mealTypeId,
    required DateTime mealDate,
    required double quantity,
    int? userId,
  }) async {
    final data = await _api.post(
      ApiEndpoint.mealRequests(hostelId),
      body: {'mealTypeId': mealTypeId, 'mealDate': formatApiDate(mealDate), 'quantity': quantity, 'userId': ?userId},
    );
    return MealRequest.fromJson(data as Json);
  }

  Future<MealRequest> updateQuantity(int hostelId, int requestId, double quantity) async => MealRequest.fromJson(
    await _api.put(ApiEndpoint.mealRequest(hostelId, requestId), body: {'quantity': quantity}) as Json,
  );

  Future<MealRequest> cancel(int hostelId, int requestId) async =>
      MealRequest.fromJson(await _api.post(ApiEndpoint.cancelMealRequest(hostelId, requestId)) as Json);

  Future<MealRequest> approve(int hostelId, int requestId) async =>
      MealRequest.fromJson(await _api.post(ApiEndpoint.approveMealRequest(hostelId, requestId)) as Json);

  Future<MealRequest> reject(int hostelId, int requestId) async =>
      MealRequest.fromJson(await _api.post(ApiEndpoint.rejectMealRequest(hostelId, requestId)) as Json);

  Future<List<DailyMeal>> dailyMeals(int hostelId, {required DateTime from, required DateTime to, int? userId}) async =>
      readList(
        await _api.get(
          ApiEndpoint.dailyMeals(hostelId),
          query: {'from': formatApiDate(from), 'to': formatApiDate(to), 'userId': userId},
        ),
        DailyMeal.fromJson,
      );

  Future<FixedMealsResult> generateFixedMeals(int hostelId, DateTime mealDate) async => FixedMealsResult.fromJson(
    await _api.post(ApiEndpoint.generateFixedMeals(hostelId), body: {'mealDate': formatApiDate(mealDate)}) as Json,
  );
}

final mealsRepositoryProvider = Provider<MealsRepository>((ref) => MealsRepository(ref.watch(apiClientProvider)));

typedef MealRequestQuery = ({int hostelId, DateTime from, DateTime to, int? userId, MealRequestStatus? status});

final mealRequestsProvider = FutureProvider.autoDispose.family<List<MealRequest>, MealRequestQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  final list = await ref
      .watch(mealsRepositoryProvider)
      .requests(q.hostelId, from: q.from, to: q.to, userId: q.userId, status: q.status);
  list.sort((a, b) {
    final d = b.mealDate.compareTo(a.mealDate);
    return d != 0 ? d : a.mealTypeId.compareTo(b.mealTypeId);
  });
  return list;
});

typedef DailyMealQuery = ({int hostelId, DateTime from, DateTime to, int? userId});

final dailyMealsProvider = FutureProvider.autoDispose.family<List<DailyMeal>, DailyMealQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  final list = await ref
      .watch(mealsRepositoryProvider)
      .dailyMeals(q.hostelId, from: q.from, to: q.to, userId: q.userId);
  list.sort((a, b) {
    final d = b.mealDate.compareTo(a.mealDate);
    return d != 0 ? d : a.mealTypeId.compareTo(b.mealTypeId);
  });
  return list;
});

/// Admin: every member's meal waiting for approval, from a month back to two months ahead
/// (the API allows 92 days). Not tied to the month selector, so nothing waiting is missed.
MealRequestQuery approvalsQuery(int hostelId, DateTime today) => (
  hostelId: hostelId,
  from: today.subtract(const Duration(days: 31)),
  to: today.add(const Duration(days: 60)),
  userId: null,
  status: MealRequestStatus.pending,
);
