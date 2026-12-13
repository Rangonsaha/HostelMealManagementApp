import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/tokens.dart';
import '../../../core/dhaka_clock.dart';
import '../../../core/enums.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/ledger.dart';
import '../../../core/widgets/month_selector.dart';
import '../../../core/widgets/rows.dart';
import '../../../core/year_month.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../hostels/data/hostels_repository.dart';
import '../../hostels/domain/hostel_models.dart';
import '../../lookups/data/lookups_repository.dart';
import '../../meals/data/meals_repository.dart';
import '../../meals/domain/meal_models.dart';
import '../../money/data/money_repository.dart';
import '../../reports/data/reports_repository.dart';
import 'home_sections.dart';
import '../../../core/l10n.dart';

/// Home: the month's statement first (what do I owe, and why), then the next two days'
/// meals, the hostel's totals and the latest money movements.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.hostelId});

  final int hostelId;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  YearMonth _month = YearMonth.current();

  @override
  Widget build(BuildContext context) {
    final hostelId = widget.hostelId;
    final detail = ref.watch(hostelDetailProvider(hostelId));
    final isAdmin = ref.watch(isHostelAdminProvider(hostelId));
    final userId = ref.watch(currentUserIdProvider);
    final today = DhakaClock().today();
    final current = YearMonth.current();
    final isCurrent = _month == current;
    final tomorrow = today.add(const Duration(days: 1));

    final billQuery = (hostelId: hostelId, month: _month);
    final moneyQuery = (hostelId: hostelId, from: _month.first, to: _month.last);
    final mealQuery = (hostelId: hostelId, from: today, to: tomorrow, userId: userId);
    final pendingQuery = (
      hostelId: hostelId,
      from: today,
      to: tomorrow,
      userId: userId,
      status: MealRequestStatus.pending,
    );

    final approvals = approvalsQuery(hostelId, today);

    Future<void> refresh() async {
      ref.invalidate(hostelDetailProvider(hostelId));
      if (isAdmin) ref.invalidate(mealRequestsProvider(approvals));
      ref.invalidate(billingProvider(billQuery));
      ref.invalidate(expensesProvider(moneyQuery));
      ref.invalidate(paymentsProvider(moneyQuery));
      if (isCurrent) {
        ref.invalidate(dailyMealsProvider(mealQuery));
        ref.invalidate(mealRequestsProvider(pendingQuery));
      }
      await ref.read(hostelDetailProvider(hostelId).future);
    }

    final payments = ref.watch(paymentsProvider(moneyQuery));

    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: AsyncValueView<HostelDetail>(
          value: detail,
          onRetry: () => ref.invalidate(hostelDetailProvider(hostelId)),
          data: (_) => ListView(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x8),
            children: [
              MonthSelector(
                value: _month,
                max: current,
                padding: const EdgeInsets.only(right: Space.x1),
                onChanged: (m) => setState(() => _month = m),
              ),
              const SizedBox(height: Space.x2),
              BalanceStatement(
                month: _month,
                value: ref.watch(billingProvider(billQuery)),
                userId: userId,
                onRetry: () => ref.invalidate(billingProvider(billQuery)),
                actions: isAdmin
                    ? [
                        StatementAction(
                          label: context.l10n.addExpense,
                          onPressed: () => context.push('/h/$hostelId/expenses/new'),
                        ),
                        StatementAction(
                          label: context.l10n.recordPayment,
                          onPressed: () => context.push('/h/$hostelId/payments/new'),
                        ),
                      ]
                    : const [],
              ),
              if (isAdmin) _WaitingForApproval(hostelId: hostelId, value: ref.watch(mealRequestsProvider(approvals))),
              if (isCurrent) ...[
                SectionHeader(
                  context.l10n.yourMeals,
                  action: TextButton.icon(
                    onPressed: () => context.push('/h/$hostelId/meals/new'),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: Text(context.l10n.request),
                  ),
                ),
                MealsAhead(
                  today: today,
                  booked: ref.watch(dailyMealsProvider(mealQuery)),
                  pending: ref.watch(mealRequestsProvider(pendingQuery)),
                  mealTypes: ref.watch(mealTypesProvider),
                  onRetry: () {
                    ref.invalidate(dailyMealsProvider(mealQuery));
                    ref.invalidate(mealRequestsProvider(pendingQuery));
                  },
                ),
              ],
              SectionHeader(isCurrent ? context.l10n.hostelThisMonth : context.l10n.hostelInMonth(_monthName(_month))),
              HostelTotals(
                value: ref.watch(billingProvider(billQuery)),
                payments: isAdmin ? payments : null,
                onRetry: () => ref.invalidate(billingProvider(billQuery)),
              ),
              SectionHeader(
                context.l10n.recentActivity,
                action: TextButton(
                  onPressed: () => context.go('/h/$hostelId/${HostelTab.money.segment}'),
                  child: Text(context.l10n.seeAll),
                ),
              ),
              RecentActivity(
                hostelId: hostelId,
                month: _month,
                today: today,
                isAdmin: isAdmin,
                expenses: ref.watch(expensesProvider(moneyQuery)),
                payments: payments,
                onRetry: () {
                  ref.invalidate(expensesProvider(moneyQuery));
                  ref.invalidate(paymentsProvider(moneyQuery));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _monthName(YearMonth m) => m.label.split(' ').first;

/// Admin: how many members' meals are waiting for approval. Hidden when none are.
class _WaitingForApproval extends StatelessWidget {
  const _WaitingForApproval({required this.hostelId, required this.value});

  final int hostelId;
  final AsyncValue<List<MealRequest>> value;

  @override
  Widget build(BuildContext context) {
    final count = value.value?.length ?? 0;
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Space.x3),
      child: Material(
        color: context.palette.pendingSoft,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: NavRow(
          icon: Icons.pending_actions_rounded,
          title: context.l10n.requestsWaiting(count),
          onTap: () => context.go('/h/$hostelId/${HostelTab.meals.segment}?tab=approvals'),
        ),
      ),
    );
  }
}
