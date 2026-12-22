import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/date_field.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/data/meal_notifications.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:hostel_meal/features/reports/data/reports_repository.dart';
import 'package:hostel_meal/features/reports/domain/report_models.dart';

class AdminSummary extends ConsumerWidget {
  const AdminSummary({super.key, required this.inbox, required this.day, required this.today, required this.onDay});

  final MealInbox inbox;
  final DateTime day;
  final DateTime today;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.palette;
    final query = (hostelId: inbox.hostelId, from: day, to: day, userId: null);
    final daily = ref.watch(dailyMealsProvider(query));
    final types = ref.watch(hostelMealTypesProvider(inbox.hostelId));
    final isToday = day == today;
    void open(String path) => context.push('/h/${inbox.hostelId}/$path?date=${formatApiDate(day)}');
    DateTime shift(int delta) => DateTime(day.year, day.month, day.day + delta);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryCard(
          label: isToday ? '${l.today}, ${formatDayMonth(day)}' : formatDate(day),
          onPick: () async {
            final picked = await pickDate(context, value: day, firstDate: DateTime(2000), lastDate: today);
            if (context.mounted && picked != null) onDay(picked);
          },
          resetLabel: l.today,
          onReset: isToday ? null : () => onDay(today),
          previousLabel: l.previousDay,
          nextLabel: l.nextDay,
          onPrevious: day.isAfter(DateTime(2000)) ? () => onDay(shift(-1)) : null,
          onNext: isToday ? null : () => onDay(shift(1)),
          child: _DayTotal(day: day, meals: daily.value, types: types.value ?? const []),
        ),
        const SizedBox(height: Space.x3),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Shortcut(
                  label: l.enterMeals,
                  icon: Icons.edit_note_rounded,
                  color: p.primary,
                  fill: p.primarySoft,
                  onTap: () => open('meals/entry'),
                ),
              ),
              const SizedBox(width: Space.x2),
              Expanded(
                child: _Shortcut(
                  label: l.addDeposit,
                  icon: Icons.south_west_rounded,
                  color: p.success,
                  fill: p.success.withValues(alpha: .10),
                  onTap: () => open('payments/new'),
                ),
              ),
              const SizedBox(width: Space.x2),
              Expanded(
                child: _Shortcut(
                  label: l.addExpense,
                  icon: Icons.north_east_rounded,
                  color: p.error,
                  fill: p.errorSoft,
                  onTap: () => open('expenses/new'),
                ),
              ),
            ],
          ),
        ),
        if (daily.hasError || types.hasError)
          InlineError(
            error: (daily.error ?? types.error)!,
            onRetry: () {
              ref.invalidate(dailyMealsProvider(query));
              ref.invalidate(mealTypesProvider);
            },
          ),
      ],
    );
  }
}

class _DayTotal extends StatelessWidget {
  const _DayTotal({required this.day, required this.meals, required this.types});

  final DateTime day;
  final List<DailyMeal>? meals;
  final List<LookupItem> types;

  @override
  Widget build(BuildContext context) {
    final names = {
      for (final t in types)
        if (t.isActive) t.id: t.name,
    };
    final totals = <int, double>{};
    var total = 0.0;
    for (final m in meals ?? const <DailyMeal>[]) {
      if (m.mealDate != day) continue;
      names.putIfAbsent(m.mealTypeId, () => m.mealType);
      totals[m.mealTypeId] = (totals[m.mealTypeId] ?? 0) + m.quantity;
      total += m.quantity;
    }
    final ids = names.keys.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.totalMeals, style: AppType.bodyStrong.copyWith(color: AppPalette.summaryTint)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      meals == null ? '—' : formatQuantity(total),
                      style: AppType.display.tabular.copyWith(fontSize: 46, color: AppPalette.onSummary),
                    ),
                  ),
                ],
              ),
            ),
            const CustomPaint(size: Size(104, 78), painter: _BowlPainter()),
          ],
        ),
        if (ids.isNotEmpty) ...[
          const SizedBox(height: Space.x3),
          const _SummaryRule(),
          const SizedBox(height: Space.x3),
          LayoutBuilder(
            builder: (context, box) {
              final columns = ids.length.clamp(1, 3);
              return Wrap(
                runSpacing: Space.x3,
                children: [
                  for (final id in ids)
                    SizedBox(
                      width: box.maxWidth / columns,
                      child: Column(
                        children: [
                          Text(
                            mealName(context, names[id]!),
                            style: AppType.label.copyWith(color: AppPalette.summaryTint),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              meals == null ? '—' : formatQuantity(totals[id] ?? 0),
                              style: AppType.title.tabular.copyWith(color: AppPalette.onSummary),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.label,
    required this.icon,
    required this.color,
    required this.fill,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color fill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: p.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.x1, vertical: Space.x3),
          child: Column(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: fill,
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: Space.x2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppType.label.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MemberSummary extends ConsumerWidget {
  const MemberSummary({
    super.key,
    required this.inbox,
    required this.month,
    required this.current,
    required this.onMonth,
  });

  final MealInbox inbox;
  final YearMonth month;
  final YearMonth current;
  final ValueChanged<YearMonth> onMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final query = (hostelId: inbox.hostelId, month: month);
    final bill = ref.watch(billingProvider(query));
    final mine = bill.value?.members.where((m) => m.userId == inbox.userId).firstOrNull;
    final missing = bill.error is ApiException && (bill.error as ApiException).kind == ApiErrorKind.notFound;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryCard(
          label: month.label,
          resetLabel: l.thisMonth,
          onReset: month == current ? null : () => onMonth(current),
          previousLabel: l.previousMonth,
          nextLabel: l.nextMonth,
          onPrevious: () => onMonth(month.previous),
          onNext: current.isAfter(month) ? () => onMonth(month.next) : null,
          child: mine != null
              ? _MemberBalance(mine)
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.x4),
                  child: Text(
                    missing || bill.hasValue
                        ? l.noMealsOrPaymentsMonth
                        : bill.hasError
                        ? l.couldNotLoad
                        : l.loadingBalance,
                    style: AppType.body.copyWith(color: AppPalette.onSummary),
                  ),
                ),
        ),
        if (bill.hasError && !missing)
          InlineError(error: bill.error!, onRetry: () => ref.invalidate(billingProvider(query))),
        const SizedBox(height: Space.x3),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => context.push('/h/${inbox.hostelId}/meals/new'),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.askForMeal),
        ),
      ],
    );
  }
}

class _MemberBalance extends StatelessWidget {
  const _MemberBalance(this.mine);

  final BillingMember mine;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        const SizedBox(height: Space.x3),
        MoneyPair(
          firstLabel: l.yourCost,
          first: mine.payable,
          secondLabel: l.youPaid,
          second: mine.paid,
          onGreen: true,
        ),
        const SizedBox(height: Space.x5),
        const _SummaryRule(),
        const SizedBox(height: Space.x4),
        Row(
          children: [
            Icon(
              mine.owes ? Icons.schedule_rounded : Icons.check_circle_outline_rounded,
              color: mine.owes ? AppPalette.summarySun : AppPalette.summaryTint,
              size: 20,
            ),
            const SizedBox(width: Space.x2),
            Expanded(
              child: Text(
                mine.owes
                    ? l.due
                    : mine.hasCredit
                    ? l.advance
                    : l.settled,
                style: AppType.bodyStrong.copyWith(color: AppPalette.onSummary),
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatMoney(mine.balance.abs()),
                  style: AppType.title.tabular.copyWith(
                    color: mine.owes ? AppPalette.summarySun : AppPalette.onSummary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class MoneyPair extends StatelessWidget {
  const MoneyPair({
    super.key,
    required this.firstLabel,
    required this.first,
    required this.secondLabel,
    required this.second,
    this.onGreen = false,
  });

  final String firstLabel;
  final double? first;
  final String secondLabel;
  final double? second;
  final bool onGreen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget figure(String label, double? amount, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppType.bodyStrong.copyWith(color: onGreen ? AppPalette.summaryTint : p.textSecondary)),
          const SizedBox(height: Space.x1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount == null ? '—' : formatMoney(amount),
              style: AppType.title.tabular.copyWith(
                color: onGreen ? AppPalette.onSummary : color,
                fontSize: onGreen ? 26 : 22,
              ),
            ),
          ),
        ],
      ),
    );
    return Row(
      children: [
        figure(firstLabel, first, p.success),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: Space.x3),
          width: 1,
          height: 44,
          color: onGreen ? AppPalette.onSummary.withValues(alpha: .25) : p.divider,
        ),
        figure(secondLabel, second, p.textPrimary),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.resetLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.onReset,
    required this.onPrevious,
    required this.onNext,
    required this.child,
    this.onPick,
  });

  final String label, resetLabel, previousLabel, nextLabel;
  final VoidCallback? onPick, onReset, onPrevious, onNext;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const ink = AppPalette.onSummary;
    final arrow = IconButton.styleFrom(foregroundColor: ink, disabledForegroundColor: ink.withValues(alpha: .35));
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppPalette.summaryGradient, borderRadius: BorderRadius.circular(18)),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.x5, Space.x1, Space.x5, Space.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Radii.sm),
                      onTap: onPick,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: kTouchTarget),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, color: ink, size: 17),
                            const SizedBox(width: Space.x2),
                            Flexible(
                              child: Text(label, style: AppType.bodyStrong.copyWith(color: ink)),
                            ),
                            if (onPick != null) const Icon(Icons.keyboard_arrow_down_rounded, color: ink, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: previousLabel,
                    onPressed: onPrevious,
                    style: arrow,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  IconButton(
                    tooltip: nextLabel,
                    onPressed: onNext,
                    style: arrow,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              if (onReset != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: ink, padding: EdgeInsets.zero),
                    onPressed: onReset,
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: Text(resetLabel),
                  ),
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRule extends StatelessWidget {
  const _SummaryRule();

  @override
  Widget build(BuildContext context) => Divider(color: AppPalette.onSummary.withValues(alpha: .24));
}

/// A steaming bowl, echoing the rice bowl on the Meal Khata mark.
class _BowlPainter extends CustomPainter {
  const _BowlPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const mint = AppPalette.summaryTint;
    const gold = AppPalette.summarySun;
    canvas.scale(size.width / 104, size.height / 78);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawOval(const Rect.fromLTWH(8, 64, 88, 9), paint..color = mint.withValues(alpha: .16));
    canvas.drawRRect(RRect.fromLTRBR(38, 60, 66, 69, const Radius.circular(4)), paint..color = gold);
    canvas.drawPath(
      Path()
        ..moveTo(16, 36)
        ..cubicTo(20, 76, 84, 76, 88, 36)
        ..close(),
      paint..color = mint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(16, 36)
        ..quadraticBezierTo(20, 59, 47, 63)
        ..quadraticBezierTo(72, 60, 78, 36)
        ..close(),
      paint..color = AppPalette.onSummary,
    );
    canvas.drawOval(const Rect.fromLTWH(14, 29, 76, 13), paint);
    canvas.drawOval(const Rect.fromLTWH(19, 32, 66, 7), paint..color = gold);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = mint;
    for (final x in [39.0, 52.0, 65.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 24)
          ..cubicTo(x + 6, 18, x - 6, 15, x, x == 52 ? 4 : 9),
        paint,
      );
    }
    paint
      ..color = gold
      ..strokeWidth = 1.8;
    for (final point in [const Offset(18, 16), const Offset(88, 23)]) {
      canvas.drawLine(point - const Offset(0, 3), point + const Offset(0, 3), paint);
      canvas.drawLine(point - const Offset(3, 0), point + const Offset(3, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_BowlPainter oldDelegate) => false;
}
