import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/core/api/api_client.dart';
import 'package:hostel_meal/core/api/api_endpoint.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/money/domain/money_models.dart';

class MoneyRepository {
  MoneyRepository(this._api);

  final ApiClient _api;

  // ---- Expenses ----

  Future<List<Expense>> expenses(int hostelId, {required DateTime from, required DateTime to, int? categoryId}) async =>
      readList(
        await _api.get(
          ApiEndpoint.expenses(hostelId),
          query: {'from': formatApiDate(from), 'to': formatApiDate(to), 'categoryId': categoryId},
        ),
        Expense.fromJson,
      );

  Future<Expense> expense(int hostelId, int expenseId) async =>
      Expense.fromJson(await _api.get(ApiEndpoint.expense(hostelId, expenseId)) as Json);

  Map<String, dynamic> _expenseBody(int categoryId, double amount, DateTime date, String? description) => {
    'categoryId': categoryId,
    'amount': amount,
    'expenseDate': formatApiDate(date),
    'description': _blankToNull(description),
  };

  Future<Expense> createExpense(
    int hostelId, {
    required int categoryId,
    required double amount,
    required DateTime date,
    String? description,
  }) async => Expense.fromJson(
    await _api.post(ApiEndpoint.expenses(hostelId), body: _expenseBody(categoryId, amount, date, description)) as Json,
  );

  Future<Expense> updateExpense(
    int hostelId,
    int expenseId, {
    required int categoryId,
    required double amount,
    required DateTime date,
    String? description,
  }) async => Expense.fromJson(
    await _api.put(ApiEndpoint.expense(hostelId, expenseId), body: _expenseBody(categoryId, amount, date, description))
        as Json,
  );

  Future<void> deleteExpense(int hostelId, int expenseId) => _api.delete(ApiEndpoint.expense(hostelId, expenseId));

  // ---- Payments ----

  Future<List<Payment>> payments(int hostelId, {required DateTime from, required DateTime to, int? userId}) async =>
      readList(
        await _api.get(
          ApiEndpoint.payments(hostelId),
          query: {'from': formatApiDate(from), 'to': formatApiDate(to), 'userId': userId},
        ),
        Payment.fromJson,
      );

  Future<Payment> payment(int hostelId, int paymentId) async =>
      Payment.fromJson(await _api.get(ApiEndpoint.payment(hostelId, paymentId)) as Json);

  Future<Payment> createPayment(
    int hostelId, {
    required int userId,
    required double amount,
    required DateTime date,
    String? description,
  }) async => Payment.fromJson(
    await _api.post(
      ApiEndpoint.payments(hostelId),
      body: {
        'userId': userId,
        'amount': amount,
        'paymentDate': formatApiDate(date),
        'description': _blankToNull(description),
      },
    ) as Json,
  );

  /// The payer cannot be changed.
  Future<Payment> updatePayment(
    int hostelId,
    int paymentId, {
    required double amount,
    required DateTime date,
    String? description,
  }) async => Payment.fromJson(
    await _api.put(
      ApiEndpoint.payment(hostelId, paymentId),
      body: {'amount': amount, 'paymentDate': formatApiDate(date), 'description': _blankToNull(description)},
    ) as Json,
  );

  Future<void> deletePayment(int hostelId, int paymentId) => _api.delete(ApiEndpoint.payment(hostelId, paymentId));

  static String? _blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
}

final moneyRepositoryProvider = Provider<MoneyRepository>((ref) => MoneyRepository(ref.watch(apiClientProvider)));

typedef MoneyQuery = ({int hostelId, DateTime from, DateTime to});

final expensesProvider = FutureProvider.autoDispose.family<List<Expense>, MoneyQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  final list = await ref.watch(moneyRepositoryProvider).expenses(q.hostelId, from: q.from, to: q.to);
  list.sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
  return list;
});

final paymentsProvider = FutureProvider.autoDispose.family<List<Payment>, MoneyQuery>((ref, q) async {
  ref.watch(currentUserIdProvider);
  final list = await ref.watch(moneyRepositoryProvider).payments(q.hostelId, from: q.from, to: q.to);
  list.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
  return list;
});

final expenseProvider = FutureProvider.autoDispose.family<Expense, ({int hostelId, int id})>(
  (ref, a) => ref.watch(moneyRepositoryProvider).expense(a.hostelId, a.id),
);

final paymentProvider = FutureProvider.autoDispose.family<Payment, ({int hostelId, int id})>(
  (ref, a) => ref.watch(moneyRepositoryProvider).payment(a.hostelId, a.id),
);
