import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/widgets/amount.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/month_selector.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/money/data/money_repository.dart';
import 'package:hostel_meal/features/money/domain/money_models.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/hostels/presentation/hostel_menu_button.dart';

class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key, required this.hostelId, this.initialMonth, this.openPayments = false});

  final int hostelId;
  final YearMonth? initialMonth;
  final bool openPayments;

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this, initialIndex: widget.openPayments ? 1 : 0)
    ..addListener(() => setState(() {}));
  late YearMonth _month = widget.initialMonth ?? YearMonth.current();

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isHostelAdminProvider(widget.hostelId));
    final query = (hostelId: widget.hostelId, from: _month.first, to: _month.last);
    return Scaffold(
      appBar: AppBar(
        leading: hostelMenuButton(context),
        title: Text(context.l10n.tabMoney),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: context.l10n.expenses),
            Tab(text: isAdmin ? context.l10n.payments : context.l10n.myPayments),
          ],
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'money-add',
              onPressed: () => context.push(
                _tabs.index == 0 ? '/h/${widget.hostelId}/expenses/new' : '/h/${widget.hostelId}/payments/new',
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(_tabs.index == 0 ? context.l10n.addExpense : context.l10n.recordPayment),
            )
          : null,
      body: Column(
        children: [
          const SizedBox(height: Space.x1),
          MonthSelector(value: _month, onChanged: (m) => setState(() => _month = m)),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _ExpenseList(key: ValueKey('e$_month'), query: query, isAdmin: isAdmin),
                _PaymentList(key: ValueKey('p$_month'), query: query, isAdmin: isAdmin),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `Total expenses                ৳31,630.00`
/// `12 entries`
class _TotalLine extends StatelessWidget {
  const _TotalLine({required this.label, required this.count, required this.amount});

  final String label;
  final int count;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: Space.x2, bottom: Space.x3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppType.label.copyWith(color: p.textSecondary)),
                const SizedBox(height: 2),
                Text(context.l10n.entries(count), style: AppType.secondary.copyWith(color: p.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: Space.x3),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Amount(amount, style: AppType.title.copyWith(fontSize: 24)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `All  Bazar  Rice  Gas …` — narrows the list (and its total) to one group.
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.options, required this.selected, required this.onSelected});

  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (options.length < 2) return const SizedBox.shrink();
    Widget chip(String label, String? value) => Padding(
      padding: const EdgeInsets.only(right: Space.x2),
      child: ChoiceChip(label: Text(label), selected: selected == value, onSelected: (_) => onSelected(value)),
    );
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.page),
        children: [chip(context.l10n.all, null), for (final o in options) chip(o, o)],
      ),
    );
  }
}

/// A date-grouped transaction list with a total and an optional filter.
class _Ledger<T> extends StatelessWidget {
  const _Ledger({
    required this.items,
    required this.dateOf,
    required this.row,
    required this.total,
    required this.filters,
  });

  final List<T> items;
  final DateTime Function(T) dateOf;
  final Widget Function(T) row;
  final Widget total;
  final Widget filters;

  @override
  Widget build(BuildContext context) {
    final today = DhakaClock().today();
    final children = <Widget>[];
    DateTime? day;
    for (final item in items) {
      final d = dateOf(item);
      if (d != day) {
        if (day != null) children.add(const Divider());
        day = d;
        children.add(GroupLabel(formatRelativeDay(d, today), first: children.isEmpty));
      }
      children
        ..add(const Divider())
        ..add(row(item));
    }
    if (items.isNotEmpty) children.add(const Divider());
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: filters),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverToBoxAdapter(child: total),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.fabClearance),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}

const _listLoading = Padding(
  padding: EdgeInsets.symmetric(horizontal: Space.page),
  child: SkeletonRows(count: 5),
);

class _ExpenseList extends ConsumerStatefulWidget {
  const _ExpenseList({super.key, required this.query, required this.isAdmin});

  final MoneyQuery query;
  final bool isAdmin;

  @override
  ConsumerState<_ExpenseList> createState() => _ExpenseListState();
}

class _ExpenseListState extends ConsumerState<_ExpenseList> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final query = widget.query;
    final value = ref.watch(expensesProvider(query));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(expensesProvider(query).future),
      child: AsyncValueView<List<Expense>>(
        value: value,
        onRetry: () => ref.invalidate(expensesProvider(query)),
        loading: (_) => _listLoading,
        data: (list) {
          if (list.isEmpty) {
            return ScrollableFill(
              child: EmptyView(
                icon: Icons.receipt_long_outlined,
                title: context.l10n.noExpensesMonth,
                message: widget.isAdmin ? context.l10n.tapAddExpense : null,
              ),
            );
          }
          // Categories by size, biggest first.
          final totals = <String, double>{};
          for (final e in list) {
            totals[e.category] = (totals[e.category] ?? 0) + e.amount;
          }
          final categories = totals.keys.toList()..sort((a, b) => totals[b]!.compareTo(totals[a]!));
          final selected = categories.contains(_category) ? _category : null;
          final shown = selected == null ? list : list.where((e) => e.category == selected).toList();
          return _Ledger<Expense>(
            items: shown,
            dateOf: (e) => e.expenseDate,
            filters: _FilterChips(
              options: categories,
              selected: selected,
              onSelected: (c) => setState(() => _category = c),
            ),
            total: _TotalLine(
              label: selected == null ? context.l10n.totalExpenses : context.l10n.categoryTotal(selected),
              count: shown.length,
              amount: shown.fold<double>(0, (s, e) => s + e.amount),
            ),
            row: (e) => TransactionRow(
              title: e.category,
              subtitle: e.description ?? context.l10n.addedBy(e.createdByName),
              amount: e.amount,
              incoming: false,
              onTap: widget.isAdmin ? () => context.push('/h/${query.hostelId}/expenses/${e.id}') : null,
            ),
          );
        },
      ),
    );
  }
}

class _PaymentList extends ConsumerStatefulWidget {
  const _PaymentList({super.key, required this.query, required this.isAdmin});

  final MoneyQuery query;
  final bool isAdmin;

  @override
  ConsumerState<_PaymentList> createState() => _PaymentListState();
}

class _PaymentListState extends ConsumerState<_PaymentList> {
  String? _member;

  @override
  Widget build(BuildContext context) {
    final query = widget.query;
    final isAdmin = widget.isAdmin;
    final value = ref.watch(paymentsProvider(query));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(paymentsProvider(query).future),
      child: AsyncValueView<List<Payment>>(
        value: value,
        onRetry: () => ref.invalidate(paymentsProvider(query)),
        loading: (_) => _listLoading,
        data: (list) {
          if (list.isEmpty) {
            return ScrollableFill(
              child: EmptyView(
                icon: Icons.payments_outlined,
                title: context.l10n.noPaymentsMonth,
                message: isAdmin ? context.l10n.tapRecordPayment : null,
              ),
            );
          }
          final names = isAdmin ? (list.map((p) => p.userName).toSet().toList()..sort()) : const <String>[];
          final selected = names.contains(_member) ? _member : null;
          final shown = selected == null ? list : list.where((p) => p.userName == selected).toList();
          return _Ledger<Payment>(
            items: shown,
            dateOf: (p) => p.paymentDate,
            filters: _FilterChips(options: names, selected: selected, onSelected: (m) => setState(() => _member = m)),
            total: _TotalLine(
              label: selected != null
                  ? context.l10n.paidBy(selected)
                  : (isAdmin ? context.l10n.totalReceived : context.l10n.totalPaid),
              count: shown.length,
              amount: shown.fold<double>(0, (s, p) => s + p.amount),
            ),
            row: (p) => TransactionRow(
              title: isAdmin ? p.userName : context.l10n.payment,
              subtitle: [
                context.l10n.receivedBy(p.receivedByName),
                if (p.description != null) p.description!,
              ].join(', '),
              amount: p.amount,
              incoming: true,
              onTap: isAdmin ? () => context.push('/h/${query.hostelId}/payments/${p.id}') : null,
            ),
          );
        },
      ),
    );
  }
}
