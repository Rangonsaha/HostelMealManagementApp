import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';

final todayProvider = Provider.autoDispose((ref) => DhakaClock().today());

typedef MealInbox = ({int hostelId, int userId, bool isAdmin});

final mealInboxProvider = Provider.autoDispose.family<MealInbox?, int>((ref, hostelId) {
  final userId = ref.watch(currentUserIdProvider);
  final detail = ref.watch(hostelDetailProvider(hostelId)).value;
  if (userId == null || detail == null) return null;
  return (hostelId: hostelId, userId: userId, isAdmin: detail.isAdmin);
});

extension MealInboxQueries on MealInbox {
  /// The API accepts at most 92 inclusive days. Poll the entire bookable range,
  /// including yesterday across midnight, and retain the older approval queue.
  MealRequestQuery query(DateTime today, {bool history = false}) => (
    hostelId: hostelId,
    from: DateTime(today.year, today.month, today.day - (history ? 31 : 1)),
    to: DateTime(today.year, today.month, today.day + (history ? -2 : requestHorizonDays)),
    userId: isAdmin ? null : userId,
    status: isAdmin ? MealRequestStatus.pending : MealRequestStatus.approved,
  );

  DateTime eventTime(MealRequest r) => isAdmin ? r.requestedAt : r.approvedAt ?? r.requestedAt;

  MealRequestQuery upcomingPending(DateTime today) => (
    hostelId: hostelId,
    from: today,
    to: DateTime(today.year, today.month, today.day + 1),
    userId: userId,
    status: MealRequestStatus.pending,
  );
}

final mealAlertsProvider = FutureProvider.autoDispose.family<List<MealRequest>, MealInbox>((ref, inbox) async {
  final today = ref.watch(todayProvider);
  final pages = await Future.wait([
    for (final history in [false, true]) ref.watch(mealRequestsProvider(inbox.query(today, history: history)).future),
  ]);
  final byId = {
    for (final r in pages.expand((page) => page))
      if (inbox.isAdmin ? r.isPending : r.userId == inbox.userId && r.isApproved) r.id: r,
  };
  return byId.values.toList()..sort((a, b) => inbox.eventTime(b).compareTo(inbox.eventTime(a)));
});

void refreshMealAlerts(WidgetRef ref, MealInbox inbox) {
  final today = ref.read(todayProvider);
  ref.invalidate(mealRequestsProvider(inbox.query(today)));
  ref.invalidate(mealRequestsProvider(inbox.query(today, history: true)));
}

/// A server timestamp per account, hostel and role. Reopening a cancelled
/// request reuses the id but gets a new requestedAt and approvedAt.
class LastRead extends AsyncNotifier<DateTime?> {
  LastRead(this.inbox);
  final MealInbox inbox;
  static const _storage = FlutterSecureStorage();
  String get _key => 'hmm.meals.read.${inbox.userId}.${inbox.hostelId}.${inbox.isAdmin}';

  @override
  Future<DateTime?> build() async {
    try {
      return DateTime.tryParse(await _storage.read(key: _key) ?? '');
    } catch (_) {
      return null;
    }
  }

  Future<void> markRead(List<MealRequest> alerts) async {
    if (alerts.isEmpty) return;
    if (state.isLoading) await future;
    if (!ref.mounted) return;
    final latest = inbox.eventTime(alerts.first);
    if (state.value != null && !latest.isAfter(state.value!)) return;
    state = AsyncData(latest);
    try {
      await _storage.write(key: _key, value: latest.toUtc().toIso8601String());
    } catch (_) {
      // The badge still clears for this session if device storage is unavailable.
    }
  }
}

final lastReadProvider = AsyncNotifierProvider.autoDispose.family<LastRead, DateTime?, MealInbox>(LastRead.new);

final unreadMealsProvider = Provider.autoDispose.family<List<MealRequest>, MealInbox>((ref, inbox) {
  final alerts = ref.watch(mealAlertsProvider(inbox)).value;
  final read = ref.watch(lastReadProvider(inbox));
  if (alerts == null || read.isLoading) return const [];
  final today = ref.watch(todayProvider);
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  return alerts.where((r) {
    if (read.value != null) return inbox.eventTime(r).isAfter(read.value!);
    // On first use, don't badge a month's worth of old meals as new approvals.
    return inbox.isAdmin ||
        !r.mealDate.isBefore(yesterday) ||
        !DhakaClock.toDhaka(inbox.eventTime(r)).isBefore(yesterday);
  }).toList();
});
