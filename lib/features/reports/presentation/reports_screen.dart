import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/widgets/amount.dart';
import 'package:hostel_meal/core/widgets/async_views.dart' show showSnack;
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/month_selector.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/reports/data/reports_repository.dart';
import 'package:hostel_meal/features/reports/domain/report_models.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/hostels/presentation/hostel_menu_button.dart';
import 'package:hostel_meal/features/reports/presentation/report_pdf.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, required this.hostelId});

  final int hostelId;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  YearMonth _month = YearMonth.current();
  bool _saving = false;

  Future<void> _download(ReportQuery q) async {
    final l = context.l10n;
    final hostel = ref.read(hostelDetailProvider(q.hostelId)).asData?.value;
    final uid = ref.read(currentUserIdProvider);
    final bill = ref.read(billingProvider(q));
    final error = bill.asError?.error;
    final missing = error is ApiException && error.kind == ApiErrorKind.notFound;
    final expenses = ref.read(expenseSummaryProvider(q)).asData?.value;
    final meals = ref.read(mealSummaryProvider(q)).asData?.value;
    final payments = ref.read(paymentSummaryProvider(q)).asData?.value;
    if (hostel == null ||
        uid == null ||
        (!missing && bill.asData == null) ||
        expenses == null ||
        meals == null ||
        payments == null) {
      showSnack(context, l.reportUnavailable, error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final bytes = await buildReportPdf(
        title: '${hostel.name}  /  ${q.month.label}',
        sections: reportSections(l,
            isAdmin: hostel.isAdmin,
            userId: uid,
            billing: bill.asData?.value,
            expenses: expenses,
            meals: meals,
            payments: payments),
      );
      if (!mounted ||
          uid != ref.read(currentUserIdProvider) ||
          hostel.isAdmin != ref.read(isHostelAdminProvider(q.hostelId))) {
        return;
      }
      final result = await FilePicker.saveFile(
        fileName: 'meal-khata-${q.hostelId}-${q.month}.pdf',
        bytes: bytes,
        mimeType: 'application/pdf',
        dialogTitle: l.downloadReport,
      );
      if (mounted && (result != null || kIsWeb)) showSnack(context, l.reportSaved);
    } catch (e) {
      if (mounted) showSnack(context, l.reportFailed, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isHostelAdminProvider(widget.hostelId));
    final q = (hostelId: widget.hostelId, month: _month);

    // Keep all four providers alive even when a long bill pushes summaries off screen.
    final billing = ref.watch(billingProvider(q));
    final expenses = ref.watch(expenseSummaryProvider(q));
    final meals = ref.watch(mealSummaryProvider(q));
    final payments = ref.watch(paymentSummaryProvider(q));
    final loading = billing.isLoading || expenses.isLoading || meals.isLoading || payments.isLoading;

    Future<void> refreshAll() async {
      ref.invalidate(billingProvider(q));
      ref.invalidate(expenseSummaryProvider(q));
      ref.invalidate(mealSummaryProvider(q));
      ref.invalidate(paymentSummaryProvider(q));
      await ref.read(billingProvider(q).future).catchError((_) => _emptyBilling);
    }

    return Scaffold(
      appBar: AppBar(
        leading: hostelMenuButton(context),
        title: Text(context.l10n.tabReports),
        actions: [
          IconButton(
            tooltip: context.l10n.downloadReport,
            onPressed: _saving || loading ? null : () => _download(q),
            icon: _saving
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          MonthSelector(value: _month, onChanged: (m) => setState(() => _month = m)),
          Expanded(
            child: RefreshIndicator(
              onRefresh: refreshAll,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x8),
                children: [
                  _BillingSection(query: q, isAdmin: isAdmin),
                  _ExpenseSummarySection(query: q),
                  _MealSummarySection(query: q, isAdmin: isAdmin),
                  _PaymentSummarySection(query: q, isAdmin: isAdmin),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _emptyBilling = MonthlyBilling(
  year: 0,
  month: 0,
  isPastPeriod: false,
  totals: const BillingTotals(totalMeals: 0, foodExpense: 0, nonFoodExpense: 0, nonFoodSharerCount: 0),
  members: const [],
  foodCategories: const [],
  roundingRule: '',
  warnings: const [],
  limitations: const [],
);

/// Inline loading / error for a section (a section failing must not hide the others).
Widget _sectionAsync<T>(AsyncValue<T> value, VoidCallback retry, Widget Function(T) data, {int rows = 3}) => value.when(
      skipLoadingOnRefresh: true,
      data: data,
      loading: () => SkeletonRows(count: rows),
      error: (e, _) => InlineError(error: e, onRetry: retry),
    );

String balanceLabel(BillingMember m) {
  final l = currentL10n();
  if (m.owes) return l.dueAmount(formatMoney(m.balance));
  if (m.hasCredit) return l.advanceAmount(formatMoney(-m.balance));
  return l.settled;
}

Color balanceColor(BuildContext context, BillingMember m) {
  final p = context.palette;
  if (m.owes) return p.error;
  if (m.hasCredit) return p.success;
  return p.textSecondary;
}

// ---------------- Billing ----------------

class _BillingSection extends ConsumerWidget {
  const _BillingSection({required this.query, required this.isAdmin});

  final ReportQuery query;
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(billingProvider(query));
    final userId = ref.watch(currentUserIdProvider);
    final notFound =
        value.asError?.error is ApiException && (value.asError!.error as ApiException).kind == ApiErrorKind.notFound;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(isAdmin ? context.l10n.monthlyBill : context.l10n.myBill, top: Space.x2),
        if (notFound)
          InlineEmpty(context.l10n.noBillThisMonth)
        else
          _sectionAsync<MonthlyBilling>(value, () => ref.invalidate(billingProvider(query)), rows: 5, (b) {
            final mine = b.members.where((m) => m.userId == userId).firstOrNull;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final w in b.warnings) ...[WarningBanner(w), const SizedBox(height: Space.x2)],
                if (mine != null) _MyBill(member: mine, mealRate: b.totals.mealRate, month: query.month),
                SectionHeader(context.l10n.howRateIsSet),
                _RateCalculation(totals: b.totals),
                if (isAdmin && b.members.isNotEmpty) ...[
                  SectionHeader(context.l10n.members),
                  _MemberBills(members: b.members),
                ],
                const SizedBox(height: Space.x2),
                _AboutBill(billing: b),
              ],
            );
          }),
      ],
    );
  }
}

/// The member's bill as a worked sum: meals × rate + shared cost − paid.
class _MyBill extends StatelessWidget {
  const _MyBill({required this.member, required this.mealRate, required this.month});

  final BillingMember member;
  final double? mealRate;
  final YearMonth month;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final color = balanceColor(context, m);
    final monthName = month.label.split(' ').first;
    final headline = m.owes
        ? context.l10n.youStillOweFor(monthName)
        : (m.hasCredit ? context.l10n.youPaidAheadFor(monthName) : context.l10n.nothingDueFor(monthName));
    final result = m.owes ? context.l10n.due : (m.hasCredit ? context.l10n.advance : context.l10n.settled);
    return Panel(
      padding: const EdgeInsets.fromLTRB(Space.x5, Space.x5, Space.x5, Space.x3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            headline,
            style: AppType.label.copyWith(color: color, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: Space.x1),
          HeroAmount(m.balance.abs()),
          const SizedBox(height: Space.x3),
          const Divider(),
          const SizedBox(height: Space.x1),
          CalcLine(label: context.l10n.myMeals, value: formatQuantity(m.meals)),
          CalcLine(op: '×', label: context.l10n.mealRate, value: mealRate == null ? '—' : formatMoney(mealRate!)),
          CalcLine(op: '=', label: context.l10n.foodCost, value: formatMoney(m.foodCost)),
          CalcLine(
            op: '+',
            label: context.l10n.sharedNonFoodCost,
            value: m.sharesNonFood ? formatMoney(m.nonFoodShare) : context.l10n.notShared,
          ),
          CalcLine(op: '=', label: context.l10n.payable, value: formatMoney(m.payable), strong: true),
          CalcLine(op: '−', label: context.l10n.paid, value: formatMoney(m.paid)),
          CalcLine(op: '=', label: result, value: formatMoney(m.balance.abs()), strong: true, color: color),
        ],
      ),
    );
  }
}

/// Hostel totals, written as the two calculations they feed: the meal rate and the shared cost.
class _RateCalculation extends StatelessWidget {
  const _RateCalculation({required this.totals});

  final BillingTotals totals;

  @override
  Widget build(BuildContext context) {
    final t = totals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        CalcLine(label: context.l10n.foodExpenses, value: formatMoney(t.foodExpense)),
        CalcLine(op: '÷', label: context.l10n.totalMeals, value: formatQuantity(t.totalMeals)),
        CalcLine(
          op: '=',
          label: context.l10n.mealRate,
          value: t.mealRate == null ? context.l10n.noMealsYetDash : formatMoney(t.mealRate!),
          strong: true,
        ),
        const SizedBox(height: Space.x4),
        const Divider(),
        CalcLine(label: context.l10n.nonFoodExpenses, value: formatMoney(t.nonFoodExpense)),
        CalcLine(op: '÷', label: context.l10n.sharedBetween, value: context.l10n.countMembers(t.nonFoodSharerCount)),
        if (t.nonFoodSharePerSharer != null)
          CalcLine(
            op: '=',
            label: context.l10n.nonFoodShareEach,
            value: formatMoney(t.nonFoodSharePerSharer!),
            strong: true,
          ),
        const Divider(),
      ],
    );
  }
}

/// Every member's balance (admins). Expand a row to see how it adds up.
class _MemberBills extends StatelessWidget {
  const _MemberBills({required this.members});

  final List<BillingMember> members;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final owing = members.where((m) => m.owes).toList();
    final outstanding = owing.fold<double>(0, (s, m) => s + m.balance);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (owing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.x2),
            child: Text(
              context.l10n.stillToCollectFrom(formatMoney(outstanding), owing.length),
              style: AppType.secondary.copyWith(color: p.textSecondary),
            ),
          ),
        LedgerGroup(children: [for (final m in members) _MemberBillTile(member: m)]),
      ],
    );
  }
}

class _MemberBillTile extends StatelessWidget {
  const _MemberBillTile({required this.member});

  final BillingMember member;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final m = member;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: Space.x3),
        iconColor: p.textSecondary,
        collapsedIconColor: p.textTertiary,
        title: Text(
          m.userName,
          style: AppType.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          context.l10n.mealsPayable(formatQuantity(m.meals), formatMoney(m.payable)) +
              (m.membershipStatus == 'active' ? '' : ', ${context.l10n.inactive}'),
          style: AppType.secondary.tabular.copyWith(color: p.textSecondary),
        ),
        trailing: Text(
          balanceLabel(m),
          style: AppType.bodyStrong.tabular.copyWith(color: balanceColor(context, m), fontSize: 14),
        ),
        children: [
          CalcLine(label: context.l10n.foodCost, value: formatMoney(m.foodCost)),
          CalcLine(
            op: '+',
            label: context.l10n.nonFoodShare,
            value: m.sharesNonFood ? formatMoney(m.nonFoodShare) : context.l10n.notShared,
          ),
          CalcLine(op: '=', label: context.l10n.payable, value: formatMoney(m.payable), strong: true),
          CalcLine(op: '−', label: context.l10n.paid, value: formatMoney(m.paid)),
        ],
      ),
    );
  }
}

class _AboutBill extends StatelessWidget {
  const _AboutBill({required this.billing});

  final MonthlyBilling billing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final small = AppType.secondary.copyWith(color: p.textSecondary);
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: EdgeInsets.zero,
        leading: Icon(Icons.info_outline_rounded, color: p.textSecondary, size: 20),
        title: Text(context.l10n.howBillCalculated, style: AppType.body.copyWith(color: p.textPrimary)),
        childrenPadding: const EdgeInsets.only(left: Space.x8 + Space.x1, bottom: Space.x4),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.billExplanation, style: small),
          if (billing.foodCategories.isNotEmpty) ...[
            const SizedBox(height: Space.x2),
            Text(context.l10n.foodCategories(billing.foodCategories.join(', ')), style: small),
          ],
          if (billing.roundingRule.isNotEmpty) ...[
            const SizedBox(height: Space.x2),
            Text(billing.roundingRule, style: small),
          ],
          for (final l in billing.limitations) ...[const SizedBox(height: Space.x2), Text('• $l', style: small)],
        ],
      ),
    );
  }
}

// ---------------- Summaries ----------------

class _ExpenseSummarySection extends ConsumerWidget {
  const _ExpenseSummarySection({required this.query});

  final ReportQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final value = ref.watch(expenseSummaryProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(context.l10n.expensesByCategory),
        _sectionAsync<List<CategoryTotal>>(value, () => ref.invalidate(expenseSummaryProvider(query)), (rows) {
          final used = rows.where((r) => r.totalAmount > 0).toList()
            ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
          if (used.isEmpty) return InlineEmpty(context.l10n.noExpensesThisMonth);
          final total = used.fold<double>(0, (s, r) => s + r.totalAmount);
          return LedgerGroup(
            children: [
              for (final r in used)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.x3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(r.categoryName, style: AppType.body.copyWith(color: p.textPrimary)),
                          ),
                          Text(
                            '${formatCount((r.totalAmount / total * 100).round())}%',
                            style: AppType.secondary.tabular.copyWith(color: p.textSecondary),
                          ),
                          const SizedBox(width: Space.x3),
                          Amount(r.totalAmount),
                        ],
                      ),
                      const SizedBox(height: Space.x2),
                      // Share of the month's spending: the one comparison worth drawing.
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : r.totalAmount / total,
                          minHeight: 4,
                          backgroundColor: p.surfaceMuted,
                          color: p.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              LedgerRow(label: context.l10n.total, value: Amount(total), emphasis: true),
            ],
          );
        }),
      ],
    );
  }
}

class _MealSummarySection extends ConsumerWidget {
  const _MealSummarySection({required this.query, required this.isAdmin});

  final ReportQuery query;
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(mealSummaryProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(isAdmin ? context.l10n.mealsByMember : context.l10n.myMeals),
        _sectionAsync<List<MealSummaryRow>>(value, () => ref.invalidate(mealSummaryProvider(query)), (rows) {
          if (rows.isEmpty) return InlineEmpty(context.l10n.noMealsThisMonth);
          final byUser = <String, List<MealSummaryRow>>{};
          for (final r in rows) {
            byUser.putIfAbsent(r.userName, () => []).add(r);
          }
          return LedgerGroup(
            children: [
              for (final entry in byUser.entries)
                LedgerRow(
                  label: isAdmin ? entry.key : context.l10n.total,
                  caption: entry.value.map((r) => '${r.mealType} ${formatQuantity(r.totalQuantity)}').join(', '),
                  value: LedgerValue(formatQuantity(entry.value.fold<double>(0, (s, r) => s + r.totalQuantity))),
                ),
            ],
          );
        }),
      ],
    );
  }
}

class _PaymentSummarySection extends ConsumerWidget {
  const _PaymentSummarySection({required this.query, required this.isAdmin});

  final ReportQuery query;
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(paymentSummaryProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(isAdmin ? context.l10n.paymentsByMember : context.l10n.myPayments),
        _sectionAsync<List<PaymentSummaryRow>>(value, () => ref.invalidate(paymentSummaryProvider(query)), (rows) {
          if (rows.isEmpty) return InlineEmpty(context.l10n.noPaymentsThisMonth);
          final total = rows.fold<double>(0, (s, r) => s + r.totalPaid);
          return LedgerGroup(
            children: [
              for (final r in rows) LedgerRow(label: r.userName, value: Amount(r.totalPaid)),
              if (rows.length > 1) LedgerRow(label: context.l10n.total, value: Amount(total), emphasis: true),
            ],
          );
        }),
      ],
    );
  }
}
