import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/core/api/api_client.dart';
import 'package:hostel_meal/core/api/api_endpoint.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/reports/domain/report_models.dart';

class ReportsRepository {
  ReportsRepository(this._api);

  final ApiClient _api;

  Future<dynamic> _get(String endpoint, YearMonth m, {int? userId}) =>
      _api.get(endpoint, query: {'year': m.year, 'month': m.month, 'userId': userId});

  Future<MonthlyBilling> billing(int hostelId, YearMonth m) async =>
      MonthlyBilling.fromJson(await _get(ApiEndpoint.billingReport(hostelId), m) as Json);

  Future<List<CategoryTotal>> expenseSummary(int hostelId, YearMonth m) async =>
      readList((await _get(ApiEndpoint.expenseSummaryReport(hostelId), m) as Json)['data'], CategoryTotal.fromJson);

  Future<double> expenseTotal(int hostelId, YearMonth m) async =>
      readDouble((await _get(ApiEndpoint.expenseTotalReport(hostelId), m) as Json)['data']);

  Future<List<MealSummaryRow>> mealSummary(int hostelId, YearMonth m) async =>
      readList((await _get(ApiEndpoint.mealSummaryReport(hostelId), m) as Json)['data'], MealSummaryRow.fromJson);

  /// The caller's own meal total (admins may pass [userId]).
  Future<double> mealUserTotal(int hostelId, YearMonth m, {int? userId}) async {
    final data = (await _get(ApiEndpoint.mealUserTotalReport(hostelId), m, userId: userId) as Json)['data'];
    return data is Map ? readDouble(data['total']) : 0;
  }

  Future<List<PaymentSummaryRow>> paymentSummary(int hostelId, YearMonth m) async =>
      readList((await _get(ApiEndpoint.paymentSummaryReport(hostelId), m) as Json)['data'], PaymentSummaryRow.fromJson);

  /// Admin only.
  Future<double> paymentTotal(int hostelId, YearMonth m) async =>
      readDouble((await _get(ApiEndpoint.paymentTotalReport(hostelId), m) as Json)['data']);
}

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) => ReportsRepository(ref.watch(apiClientProvider)));

typedef ReportQuery = ({int hostelId, YearMonth month});

final billingProvider = FutureProvider.autoDispose.family<MonthlyBilling, ReportQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(reportsRepositoryProvider).billing(q.hostelId, q.month);
});

final expenseSummaryProvider = FutureProvider.autoDispose.family<List<CategoryTotal>, ReportQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(reportsRepositoryProvider).expenseSummary(q.hostelId, q.month);
});

final mealSummaryProvider = FutureProvider.autoDispose.family<List<MealSummaryRow>, ReportQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(reportsRepositoryProvider).mealSummary(q.hostelId, q.month);
});

final paymentSummaryProvider = FutureProvider.autoDispose.family<List<PaymentSummaryRow>, ReportQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(reportsRepositoryProvider).paymentSummary(q.hostelId, q.month);
});

final myMealTotalProvider = FutureProvider.autoDispose.family<double, ReportQuery>((ref, q) async {
  final userId = ref.watch(currentUserIdProvider);
  return ref.watch(reportsRepositoryProvider).mealUserTotal(q.hostelId, q.month, userId: userId);
});
