import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/presentation/hostel_menu_button.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/data/meal_notifications.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/presentation/meal_notifications.dart';
import 'package:hostel_meal/features/money/data/money_repository.dart';
import 'package:hostel_meal/features/reports/data/reports_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/features/home/presentation/home_sections.dart';
import 'package:hostel_meal/features/home/presentation/home_summary.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.hostelId});

  final int hostelId;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Null follows today, including when the app resumes on a new Dhaka day.
  DateTime? _selectedDay;
  YearMonth? _selectedMonth;

  @override
  Widget build(BuildContext context) {
    final hostelId = widget.hostelId;
    final detail = ref.watch(hostelDetailProvider(hostelId));
    final inbox = ref.watch(mealInboxProvider(hostelId));
    final today = ref.watch(todayProvider);
    final current = YearMonth(today.year, today.month);
    final day = _selectedDay ?? today;
    final month = inbox?.isAdmin == true ? YearMonth(day.year, day.month) : _selectedMonth ?? current;

    Future<void> refresh() async {
      ref.invalidate(hostelDetailProvider(hostelId));
      ref.invalidate(todayProvider);
      ref.invalidate(mealTypesProvider);
      ref.invalidate(dailyMealsProvider);
      ref.invalidate(billingProvider);
      ref.invalidate(expensesProvider);
      ref.invalidate(paymentsProvider);
      ref.invalidate(mealRequestsProvider);
      try {
        await ref.read(hostelDetailProvider(hostelId).future);
      } catch (_) {
        // The page and each independent section provide their own retry actions.
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: hostelMenuButton(context),
        title: Text(detail.value?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (inbox != null) MealBell(inbox: inbox),
          const SizedBox(width: Space.x2),
        ],
      ),
      body: AsyncValueView(
        value: detail,
        onRetry: () => ref.invalidate(hostelDetailProvider(hostelId)),
        data: (_) {
          if (inbox == null) return const LoadingView();
          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(Space.page, Space.x2, Space.page, Space.x8),
              children: [
                if (inbox.isAdmin)
                  AdminSummary(
                    inbox: inbox,
                    day: day,
                    today: today,
                    onDay: (d) => setState(() => _selectedDay = d == today ? null : d),
                  )
                else
                  MemberSummary(
                    inbox: inbox,
                    month: month,
                    current: current,
                    onMonth: (m) => setState(() => _selectedMonth = m == current ? null : m),
                  ),
                MealNotice(inbox: inbox),
                if (inbox.isAdmin)
                  HostelMoney(hostelId: hostelId, month: month)
                else ...[
                  if (month == current) MemberMeals(inbox: inbox, today: today),
                  MemberCosts(inbox: inbox, month: month),
                ],
                SectionHeader(
                  inbox.isAdmin ? context.l10n.recentActivity : context.l10n.myPayments,
                  top: Space.x4,
                  action: TextButton(
                    onPressed: () => context.go(
                      '/h/$hostelId/money?date=${formatApiDate(month.first)}${inbox.isAdmin ? '' : '&tab=payments'}',
                    ),
                    child: Text(context.l10n.seeAll),
                  ),
                ),
                RecentActivity(inbox: inbox, month: month, today: today),
              ],
            ),
          );
        },
      ),
    );
  }
}
