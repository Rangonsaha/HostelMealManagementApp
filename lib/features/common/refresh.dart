import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hostels/data/hostels_repository.dart';
import '../meals/data/meals_repository.dart';
import '../money/data/money_repository.dart';
import '../reports/data/reports_repository.dart';

/// After any write, refetch every list and report that could have changed.
/// The lists are small, and always showing fresh server data is simpler and safer than patching caches.
void refreshAfterWrite(WidgetRef ref) {
  ref.invalidate(mealRequestsProvider);
  ref.invalidate(dailyMealsProvider);
  ref.invalidate(expensesProvider);
  ref.invalidate(paymentsProvider);
  ref.invalidate(expenseProvider);
  ref.invalidate(paymentProvider);
  ref.invalidate(billingProvider);
  ref.invalidate(expenseSummaryProvider);
  ref.invalidate(mealSummaryProvider);
  ref.invalidate(paymentSummaryProvider);
  ref.invalidate(myMealTotalProvider);
  ref.invalidate(hostelMembersProvider);
}
