import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/amount.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/data/meal_notifications.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:hostel_meal/features/money/data/money_repository.dart';
import 'package:hostel_meal/features/money/domain/money_models.dart';
import 'package:hostel_meal/features/reports/data/reports_repository.dart';
import 'package:hostel_meal/features/home/presentation/home_summary.dart';

MoneyQuery _moneyQuery(int hostelId, YearMonth month) => (hostelId: hostelId, from: month.first, to: month.last);

/// Use the same full monthly ledgers as the Money tab, including expenses
/// that haven't been assigned a food/non-food billing category.
class HostelMoney extends ConsumerWidget {
  const HostelMoney({super.key, required this.hostelId, required this.month});

  final int hostelId;
  final YearMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.palette;
    final query = _moneyQuery(hostelId, month);
    final payments = ref.watch(paymentsProvider(query));
    final expenses = ref.watch(expensesProvider(query));
    final paid = payments.value?.fold<double>(0, (sum, x) => sum + x.amount);
    final spent = expenses.value?.fold<double>(0, (sum, x) => sum + x.amount);
    final balance = paid == null || spent == null ? null : paid - spent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.hostelInMonth(month.label), top: Space.x3),
        Panel(
          child: Column(
            children: [
              MoneyPair(firstLabel: l.totalDeposits, first: paid, secondLabel: l.totalExpenses, second: spent),
              const SizedBox(height: Space.x4),
              const Divider(),
              if (payments.hasError || expenses.hasError)
                InlineError(
                  error: (payments.error ?? expenses.error)!,
                  onRetry: () {
                    ref.invalidate(paymentsProvider(query));
                    ref.invalidate(expensesProvider(query));
                  },
                )
              else
                LedgerRow(
                  label: l.cashBalance,
                  padding: const EdgeInsets.only(top: Space.x3),
                  value: balance == null
                      ? const Skeleton(width: 72)
                      : Amount(balance, signed: balance < 0, color: balance < -.004 ? p.error : p.primary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class MemberCosts extends ConsumerWidget {
  const MemberCosts({super.key, required this.inbox, required this.month});

  final MealInbox inbox;
  final YearMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bill = ref.watch(billingProvider((hostelId: inbox.hostelId, month: month))).value;
    final mine = bill?.members.where((m) => m.userId == inbox.userId).firstOrNull;
    if (mine == null || bill == null) return const SizedBox.shrink();
    final l = context.l10n;
    final rate = bill.totals.mealRate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.costBreakdown, top: Space.x4),
        LedgerGroup(
          children: [
            LedgerRow(
              label: l.foodCost,
              caption: rate == null
                  ? l.mealsRateNotSet(formatQuantity(mine.meals))
                  : '${l.mealsCount(formatQuantity(mine.meals))} × ${formatMoney(rate)}',
              value: Amount(mine.foodCost),
            ),
            if (mine.sharesNonFood || mine.nonFoodShare > 0)
              LedgerRow(
                label: l.sharedCosts,
                caption: bill.totals.nonFoodSharerCount > 1 ? l.splitWays(bill.totals.nonFoodSharerCount) : null,
                value: Amount(mine.nonFoodShare),
              ),
          ],
        ),
      ],
    );
  }
}

class MemberMeals extends ConsumerWidget {
  const MemberMeals({super.key, required this.inbox, required this.today});

  final MealInbox inbox;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final booked = (hostelId: inbox.hostelId, from: today, to: tomorrow, userId: inbox.userId);
    final pending = inbox.upcomingPending(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          context.l10n.yourMeals,
          top: Space.x3,
          action: TextButton(
            onPressed: () => context.go('/h/${inbox.hostelId}/meals'),
            child: Text(context.l10n.seeAll),
          ),
        ),
        MealsAhead(
          today: today,
          booked: ref
              .watch(dailyMealsProvider(booked))
              .whenData((list) => list.where((m) => m.userId == inbox.userId).toList()),
          pending: ref
              .watch(mealRequestsProvider(pending))
              .whenData((list) => list.where((r) => r.userId == inbox.userId && r.isPending).toList()),
          mealTypes: ref.watch(hostelMealTypesProvider(inbox.hostelId)),
          onRetry: () {
            ref.invalidate(dailyMealsProvider(booked));
            ref.invalidate(mealRequestsProvider(pending));
            ref.invalidate(mealTypesProvider);
          },
        ),
      ],
    );
  }
}

/// A small table: one row per meal type, one column per day. Booked quantities,
/// requests still waiting for approval, and how much of a booking is the fixed meal.
class MealsAhead extends StatelessWidget {
  const MealsAhead({
    super.key,
    required this.today,
    required this.booked,
    required this.pending,
    required this.mealTypes,
    required this.onRetry,
  });

  final DateTime today;
  final AsyncValue<List<DailyMeal>> booked;
  final AsyncValue<List<MealRequest>> pending;
  final AsyncValue<List<LookupItem>> mealTypes;
  final VoidCallback onRetry;

  static const double _col = 92;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final meals = booked.value;
    if (meals == null) {
      return booked.hasError ? InlineError(error: booked.error!, onRetry: onRetry) : const SkeletonRows(count: 3);
    }
    final error = pending.error ?? mealTypes.error;
    if (error != null) return InlineError(error: error, onRetry: onRetry);
    final waiting = pending.value ?? const <MealRequest>[];
    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    // Every meal type the hostel serves, plus any type that appears in the data (e.g. a retired one).
    final types = <int, String>{
      for (final t in mealTypes.value ?? const <LookupItem>[])
        if (t.isActive) t.id: t.name,
    };
    for (final m in meals) {
      types.putIfAbsent(m.mealTypeId, () => m.mealType);
    }
    for (final r in waiting) {
      types.putIfAbsent(r.mealTypeId, () => r.mealType);
    }
    final ids = types.keys.toList()..sort();

    if (ids.isEmpty) return InlineEmpty(context.l10n.noMealsTodayTomorrow);

    _Cell cell(int typeId, DateTime day) {
      final b = meals.where((m) => m.mealTypeId == typeId && m.mealDate == day);
      final w = waiting.where((r) => r.mealTypeId == typeId && r.mealDate == day);
      return _Cell(
        booked: b.fold<double>(0, (s, m) => s + m.quantity),
        fixed: b.fold<double>(0, (s, m) => s + m.fixedQuantity),
        pending: w.fold<double>(0, (s, r) => s + r.quantity),
      );
    }

    final head = AppType.caption.copyWith(color: p.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Space.x2),
          child: Row(
            children: [
              const Spacer(),
              SizedBox(
                width: _col,
                child: Text(context.l10n.today, style: head, textAlign: TextAlign.end, maxLines: 1),
              ),
              SizedBox(
                width: _col,
                child: Text(context.l10n.tomorrow, style: head, textAlign: TextAlign.end, maxLines: 1),
              ),
            ],
          ),
        ),
        LedgerGroup(
          children: [
            for (final id in ids)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.x3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(mealName(context, types[id]!), style: AppType.body.copyWith(color: p.textPrimary)),
                    ),
                    SizedBox(width: _col, child: cell(id, today)),
                    SizedBox(width: _col, child: cell(id, tomorrow)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.booked, required this.fixed, required this.pending});

  final double booked;
  final double fixed;
  final double pending;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final extra = booked - fixed;
    final note = AppType.caption.tabular;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (booked > 0)
          Text(formatQuantity(booked), style: AppType.bodyStrong.tabular.copyWith(color: p.textPrimary))
        else if (pending <= 0)
          Text('—', style: AppType.body.copyWith(color: p.textTertiary)),
        if (booked > 0 && fixed > 0)
          Text(
            extra > 0 ? context.l10n.fixedPlus(formatQuantity(fixed), formatQuantity(extra)) : context.l10n.fixedOnly,
            style: note.copyWith(color: p.textSecondary),
            textAlign: TextAlign.end,
          ),
        if (pending > 0)
          Text(
            context.l10n.pendingQty(formatQuantity(pending)),
            style: note.copyWith(color: p.pending),
            textAlign: TextAlign.end,
          ),
      ],
    );
  }
}

class _Entry {
  const _Entry({
    required this.date,
    required this.createdAt,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.incoming,
    required this.route,
  });

  final DateTime date;
  final DateTime createdAt;
  final String title;
  final String subtitle;
  final double amount;
  final bool incoming;
  final String route;
}

/// The latest expenses and payments of the month, newest first, grouped by day.
class RecentActivity extends ConsumerWidget {
  const RecentActivity({super.key, required this.inbox, required this.month, required this.today});
  final MealInbox inbox;
  final YearMonth month;
  final DateTime today;

  static const int _limit = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hostelId = inbox.hostelId;
    final isAdmin = inbox.isAdmin;
    final query = _moneyQuery(hostelId, month);
    final payments = ref.watch(paymentsProvider(query));
    final expenses = isAdmin ? ref.watch(expensesProvider(query)) : const AsyncData(<Expense>[]);
    final ex = expenses.value;
    final pay = payments.value;
    if (ex == null || pay == null) {
      final error = expenses.error ?? payments.error;
      if (error == null) return const SkeletonRows(count: 3);
      // An admin already has a retry action next to the totals.
      return isAdmin
          ? const SizedBox.shrink()
          : InlineError(error: error, onRetry: () => ref.invalidate(paymentsProvider(query)));
    }

    final entries =
        <_Entry>[
          if (isAdmin)
            for (final e in ex)
              _Entry(
                date: e.expenseDate,
                createdAt: e.createdAt,
                title: e.category,
                subtitle: e.description ?? context.l10n.addedBy(e.createdByName),
                amount: e.amount,
                incoming: false,
                route: '/h/$hostelId/expenses/${e.id}',
              ),
          for (final p in pay)
            if (isAdmin || p.userId == inbox.userId)
              _Entry(
                date: p.paymentDate,
                createdAt: p.createdAt,
                title: isAdmin ? p.userName : context.l10n.yourPayment,
                subtitle: [
                  context.l10n.receivedBy(p.receivedByName),
                  if (p.description != null) p.description!,
                ].join(', '),
                amount: p.amount,
                incoming: true,
                route: '/h/$hostelId/payments/${p.id}',
              ),
        ]..sort((a, b) {
          final d = b.date.compareTo(a.date);
          return d != 0 ? d : b.createdAt.compareTo(a.createdAt);
        });

    if (entries.isEmpty) {
      return InlineEmpty(
        isAdmin ? context.l10n.noActivityIn(month.label.split(' ').first) : context.l10n.noPaymentsMonth,
      );
    }

    final shown = entries.take(_limit).toList();
    final children = <Widget>[];
    DateTime? day;
    for (final e in shown) {
      if (e.date != day) {
        day = e.date;
        children.add(GroupLabel(formatRelativeDay(e.date, today), first: children.isEmpty));
      }
      children
        ..add(const Divider())
        ..add(
          TransactionRow(
            title: e.title,
            subtitle: e.subtitle,
            amount: e.amount,
            incoming: e.incoming,
            onTap: isAdmin ? () => context.push(e.route) : null,
          ),
        );
    }
    children.add(const Divider());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}
