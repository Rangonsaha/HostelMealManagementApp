import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/typography.dart';
import '../../../core/enums.dart';
import '../../../core/format.dart';
import '../../../core/widgets/amount.dart';
import '../../../core/widgets/ledger.dart';
import '../../../core/widgets/rows.dart';
import '../../../core/year_month.dart';
import '../../lookups/data/lookups_repository.dart';
import '../../meals/domain/meal_models.dart';
import '../../money/domain/money_models.dart';
import '../../reports/domain/report_models.dart';
import '../../../core/l10n.dart';

bool _isNotFound(Object? e) => e is ApiException && e.kind == ApiErrorKind.notFound;

String _monthName(YearMonth m) => m.label.split(' ').first;

// ───────────────────────────── Balance statement ─────────────────────────────

class StatementAction {
  const StatementAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// The member's balance for the month, with the lines it is made of, so the figure
/// can be checked at a glance: meals × rate + shared costs − paid.
class BalanceStatement extends StatelessWidget {
  const BalanceStatement({
    super.key,
    required this.month,
    required this.value,
    required this.userId,
    required this.onRetry,
    this.actions = const [],
  });

  final YearMonth month;
  final AsyncValue<MonthlyBilling> value;
  final int? userId;
  final VoidCallback onRetry;
  final List<StatementAction> actions;

  @override
  Widget build(BuildContext context) {
    final bill = value.value;
    final Widget body;
    if (bill != null) {
      body = _StatementBody(bill: bill, month: month, userId: userId);
    } else if (value.hasError && _isNotFound(value.error)) {
      body = _StatementMessage(
        title: context.l10n.noBillFor(_monthName(month)),
        message: context.l10n.nothingRecordedMonth,
      );
    } else if (value.hasError) {
      body = InlineError(error: value.error!, onRetry: onRetry);
    } else {
      body = const _StatementSkeleton();
    }

    return Panel(
      padding: const EdgeInsets.fromLTRB(Space.x5, Space.x5, Space.x5, Space.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSwitcher(
            duration: Motion.of(context, Motion.medium),
            switchInCurve: Motion.curve,
            layoutBuilder: (current, previous) =>
                Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
            child: KeyedSubtree(key: ValueKey('${month}_${bill != null}_${value.hasError}'), child: body),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: Space.x4),
            Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: Space.x2),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: actions[i].onPressed,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: Space.x2, vertical: Space.x2),
                      ),
                      child: Text(actions[i].label, maxLines: 2, textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatementBody extends StatelessWidget {
  const _StatementBody({required this.bill, required this.month, required this.userId});

  final MonthlyBilling bill;
  final YearMonth month;
  final int? userId;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mine = bill.members.where((m) => m.userId == userId).firstOrNull;
    final name = _monthName(month);
    final running = month == YearMonth.current();

    if (mine == null) {
      return _StatementMessage(title: context.l10n.noBillForYou(name), message: context.l10n.noMealsOrPaymentsMonth);
    }

    final (label, color) = mine.owes
        ? (running ? context.l10n.dueSoFarIn(name) : context.l10n.dueFor(name), p.error)
        : mine.hasCredit
        ? (running ? context.l10n.paidAdvanceFor(name) : context.l10n.advanceFor(name), p.success)
        : (context.l10n.settledFor(name), p.textSecondary);

    final rate = bill.totals.mealRate;
    final rows = <Widget>[
      LedgerRow(
        label: context.l10n.yourMeals,
        caption: rate == null
            ? context.l10n.mealsRateNotSet(formatQuantity(mine.meals))
            : '${formatQuantity(mine.meals)} × ${formatMoney(rate)}',
        value: Amount(mine.foodCost),
        padding: const EdgeInsets.symmetric(vertical: Space.x2),
      ),
      if (mine.sharesNonFood || mine.nonFoodShare > 0)
        LedgerRow(
          label: context.l10n.sharedCosts,
          caption: bill.totals.nonFoodSharerCount > 1 ? context.l10n.splitWays(bill.totals.nonFoodSharerCount) : null,
          value: Amount(mine.nonFoodShare),
          padding: const EdgeInsets.symmetric(vertical: Space.x2),
        ),
      LedgerRow(
        label: context.l10n.youPaid,
        value: Amount(mine.paid > 0 ? -mine.paid : 0, signed: mine.paid > 0),
        padding: const EdgeInsets.symmetric(vertical: Space.x2),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppType.label.copyWith(color: color, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: Space.x1),
        HeroAmount(mine.balance.abs()),
        const SizedBox(height: Space.x3),
        const Divider(),
        const SizedBox(height: Space.x1),
        ...rows,
      ],
    );
  }
}

class _StatementMessage extends StatelessWidget {
  const _StatementMessage({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppType.heading.copyWith(color: p.textPrimary)),
        const SizedBox(height: Space.x1),
        Text(message, style: AppType.secondary.copyWith(color: p.textSecondary)),
      ],
    );
  }
}

class _StatementSkeleton extends StatelessWidget {
  const _StatementSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingBalance,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(width: 140),
          SizedBox(height: Space.x3),
          Skeleton(width: 190, height: 34, radius: 8),
          SizedBox(height: Space.x5),
          Skeleton(height: 12),
          SizedBox(height: Space.x3),
          Skeleton(width: 220, height: 12),
        ],
      ),
    );
  }
}

// ───────────────────────────── Meals: today and tomorrow ─────────────────────────────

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
    final waiting = pending.value ?? const <MealRequest>[];
    final tomorrow = today.add(const Duration(days: 1));

    // Every active meal type, plus any type that appears in the data (e.g. a retired one).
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
                      child: Text(types[id]!, style: AppType.body.copyWith(color: p.textPrimary)),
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

// ───────────────────────────── Hostel totals ─────────────────────────────

/// Hostel-wide figures for the month, with the meal rate's derivation spelled out.
class HostelTotals extends StatelessWidget {
  const HostelTotals({super.key, required this.value, required this.onRetry, this.payments});

  final AsyncValue<MonthlyBilling> value;
  final VoidCallback onRetry;

  /// Admins only: every member's payments, summed as context.l10n.depositsReceived.
  final AsyncValue<List<Payment>>? payments;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bill = value.value;
    if (bill == null) {
      if (value.hasError && _isNotFound(value.error)) {
        return InlineEmpty(context.l10n.noFiguresMonth);
      }
      return value.hasError ? InlineError(error: value.error!, onRetry: onRetry) : const SkeletonRows(count: 4);
    }
    final t = bill.totals;
    final deposits = payments;
    return LedgerGroup(
      children: [
        LedgerRow(
          label: context.l10n.expenses,
          caption: context.l10n.foodAndOther(formatMoney(t.foodExpense), formatMoney(t.nonFoodExpense)),
          value: Amount(t.foodExpense + t.nonFoodExpense),
        ),
        LedgerRow(label: context.l10n.meals, value: LedgerValue(formatQuantity(t.totalMeals))),
        LedgerRow(
          label: context.l10n.mealRate,
          caption: t.mealRate == null ? context.l10n.setOnceMealsRecorded : context.l10n.foodExpensesPerMeal,
          value: t.mealRate == null ? LedgerValue('—', color: p.textTertiary) : Amount(t.mealRate!),
        ),
        if (deposits != null)
          LedgerRow(
            label: context.l10n.depositsReceived,
            value: switch (deposits) {
              AsyncValue(:final value?) => Amount(value.fold<double>(0, (s, x) => s + x.amount)),
              AsyncValue(hasError: true) => LedgerValue('—', color: p.textTertiary),
              _ => const Skeleton(width: 72),
            },
          ),
      ],
    );
  }
}

// ───────────────────────────── Recent activity ─────────────────────────────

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
class RecentActivity extends StatelessWidget {
  const RecentActivity({
    super.key,
    required this.hostelId,
    required this.month,
    required this.today,
    required this.isAdmin,
    required this.expenses,
    required this.payments,
    required this.onRetry,
  });

  final int hostelId;
  final YearMonth month;
  final DateTime today;
  final bool isAdmin;
  final AsyncValue<List<Expense>> expenses;
  final AsyncValue<List<Payment>> payments;
  final VoidCallback onRetry;

  static const int _limit = 6;

  @override
  Widget build(BuildContext context) {
    final ex = expenses.value;
    final pay = payments.value;
    if (ex == null || pay == null) {
      final error = expenses.error ?? payments.error;
      return error != null ? InlineError(error: error, onRetry: onRetry) : const SkeletonRows(count: 3);
    }

    final entries =
        <_Entry>[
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
      return InlineEmpty(context.l10n.noActivityIn(_monthName(month)));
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
