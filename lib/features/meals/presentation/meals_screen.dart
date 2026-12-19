import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/typography.dart';
import '../../../core/dhaka_clock.dart';
import '../../../core/format.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/ledger.dart';
import '../../../core/widgets/month_selector.dart';
import '../../../core/widgets/rows.dart';
import '../../../core/year_month.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../hostels/data/hostels_repository.dart';
import '../data/meal_notifications.dart';
import '../data/meals_repository.dart';
import '../domain/meal_models.dart';
import 'meal_widgets.dart';
import '../../../core/l10n.dart';
import '../../hostels/presentation/hostel_menu_button.dart';

class MealsScreen extends ConsumerStatefulWidget {
  const MealsScreen({super.key, required this.hostelId, this.openApprovals = false, this.initialMonth});

  final int hostelId;
  final YearMonth? initialMonth;

  /// Start on the admin's Approvals tab (from the home screen's "waiting" row).
  final bool openApprovals;

  @override
  ConsumerState<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends ConsumerState<MealsScreen> {
  late YearMonth _month = widget.initialMonth ?? YearMonth.current();

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isHostelAdminProvider(widget.hostelId));
    final tabs = [
      Tab(text: context.l10n.myRequests),
      if (isAdmin) Tab(text: context.l10n.approvals),
      Tab(text: context.l10n.dailyMeals),
    ];
    final today = ref.watch(todayProvider);
    final last = DateTime(today.year, today.month, today.day + requestHorizonDays);
    final max = YearMonth(last.year, last.month);
    Widget monthTab(Widget child) => Column(
      children: [
        const SizedBox(height: Space.x1),
        MonthSelector(value: _month, onChanged: (m) => setState(() => _month = m), max: max),
        Expanded(child: child),
      ],
    );
    return DefaultTabController(
      key: ValueKey((isAdmin, widget.openApprovals)),
      length: tabs.length,
      initialIndex: isAdmin && widget.openApprovals ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          leading: hostelMenuButton(context),
          title: Text(context.l10n.meals),
          actions: [
            if (isAdmin)
              Padding(
                padding: const EdgeInsets.only(right: Space.x2),
                child: TextButton.icon(
                  onPressed: () => context.push('/h/${widget.hostelId}/meals/entry'),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text(context.l10n.enterMeals),
                ),
              ),
          ],
          bottom: TabBar(tabs: tabs),
        ),
        floatingActionButton: RequestMealFab(hostelId: widget.hostelId, isAdmin: isAdmin),
        body: TabBarView(
          children: [
            monthTab(_MyRequests(hostelId: widget.hostelId, month: _month)),
            if (isAdmin) _Approvals(hostelId: widget.hostelId),
            monthTab(_DailyMeals(hostelId: widget.hostelId, isAdmin: isAdmin, month: _month)),
          ],
        ),
      ),
    );
  }
}

/// Groups a date-sorted list into `(day, items)` runs.
List<(DateTime, List<T>)> _byDay<T>(List<T> items, DateTime Function(T) dateOf) {
  final out = <(DateTime, List<T>)>[];
  for (final item in items) {
    final d = dateOf(item);
    if (out.isEmpty || out.last.$1 != d) out.add((d, <T>[]));
    out.last.$2.add(item);
  }
  return out;
}

class _MyRequests extends ConsumerWidget {
  const _MyRequests({required this.hostelId, required this.month});

  final int hostelId;
  final YearMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);
    final isAdmin = ref.watch(isHostelAdminProvider(hostelId));
    final query = (hostelId: hostelId, from: month.first, to: month.last, userId: userId, status: null);
    final requests = ref.watch(mealRequestsProvider(query));
    final today = DhakaClock().today();
    return RefreshIndicator(
      onRefresh: () => ref.refresh(mealRequestsProvider(query).future),
      child: AsyncValueView<List<MealRequest>>(
        value: requests,
        onRetry: () => ref.invalidate(mealRequestsProvider(query)),
        loading: (_) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: Space.page),
          child: SkeletonRows(count: 5),
        ),
        data: (list) {
          if (list.isEmpty) {
            return ScrollableFill(
              child: EmptyView(
                icon: Icons.no_meals_outlined,
                title: context.l10n.noMealRequestsMonth,
                message: isAdmin ? context.l10n.tapRequestMeal : context.l10n.tapToRequest,
              ),
            );
          }
          final waiting = list.where((r) => r.isPending).length;
          final children = <Widget>[
            if (waiting > 0)
              Padding(
                padding: const EdgeInsets.only(top: Space.x2),
                child: StatusChip(context.l10n.requestsWaiting(waiting), color: context.palette.pending),
              ),
          ];
          for (final (day, items) in _byDay(list, (r) => r.mealDate)) {
            children.add(GroupLabel(formatRelativeDay(day, today), first: children.isEmpty));
            for (final r in items) {
              children
                ..add(const Divider())
                ..add(MealRequestTile(hostelId: hostelId, request: r));
            }
            children.add(const Divider());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.x1, Space.fabClearance),
            children: children,
          );
        },
      ),
    );
  }
}

class _Approvals extends ConsumerWidget {
  const _Approvals({required this.hostelId});

  final int hostelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final inbox = ref.watch(mealInboxProvider(hostelId));
    if (inbox == null || !inbox.isAdmin) return const SizedBox.shrink();
    final requests = ref.watch(mealAlertsProvider(inbox));
    return RefreshIndicator(
      onRefresh: () async {
        refreshMealAlerts(ref, inbox);
        await ref.read(mealAlertsProvider(inbox).future).catchError((_) => <MealRequest>[]);
      },
      child: AsyncValueView<List<MealRequest>>(
        value: requests.isLoading && requests.hasValue ? AsyncData(requests.requireValue) : requests,
        onRetry: () => refreshMealAlerts(ref, inbox),
        loading: (_) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: Space.page),
          child: SkeletonRows(count: 5),
        ),
        data: (list) {
          if (list.isEmpty) {
            return ScrollableFill(
              child: EmptyView(
                icon: Icons.task_alt_rounded,
                title: context.l10n.allCaughtUp,
                message: context.l10n.noMealsWaiting,
              ),
            );
          }
          final sorted = [...list]..sort((a, b) => a.mealDate.compareTo(b.mealDate));
          final children = <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: Space.x2),
              child: StatusChip(context.l10n.requestsWaiting(sorted.length), color: context.palette.pending),
            ),
          ];
          for (final (day, items) in _byDay(sorted, (r) => r.mealDate)) {
            children.add(GroupLabel(formatRelativeDay(day, today)));
            for (final r in items) {
              children
                ..add(const Divider())
                ..add(MealRequestTile(hostelId: hostelId, request: r, showName: true));
            }
            children.add(const Divider());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.x1, Space.fabClearance),
            children: children,
          );
        },
      ),
    );
  }
}

class _DailyMeals extends ConsumerWidget {
  const _DailyMeals({required this.hostelId, required this.isAdmin, required this.month});

  final int hostelId;
  final bool isAdmin;
  final YearMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final query = (hostelId: hostelId, from: month.first, to: month.last, userId: null);
    final meals = ref.watch(dailyMealsProvider(query));
    final today = DhakaClock().today();
    return RefreshIndicator(
      onRefresh: () => ref.refresh(dailyMealsProvider(query).future),
      child: AsyncValueView<List<DailyMeal>>(
        value: meals,
        onRetry: () => ref.invalidate(dailyMealsProvider(query)),
        loading: (_) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: Space.page),
          child: SkeletonRows(count: 5),
        ),
        data: (list) {
          if (list.isEmpty) {
            return ScrollableFill(
              child: EmptyView(
                icon: Icons.calendar_month_outlined,
                title: context.l10n.noMealsBookedMonth,
                message: context.l10n.approvedAndFixedAppear,
              ),
            );
          }
          double sum(Iterable<DailyMeal> m) => m.fold<double>(0, (s, x) => s + x.quantity);
          final total = sum(list);
          final fixed = list.fold<double>(0, (s, m) => s + m.fixedQuantity);

          // Per meal type, in meal-type order.
          final byType = <int, (String, double)>{};
          for (final m in list) {
            final prev = byType[m.mealTypeId];
            byType[m.mealTypeId] = (m.mealType, (prev?.$2 ?? 0) + m.quantity);
          }
          final typeIds = byType.keys.toList()..sort();

          final children = <Widget>[
            // Month summary: the total, and what it's made of.
            Padding(
              padding: const EdgeInsets.only(top: Space.x2, bottom: Space.x2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAdmin ? context.l10n.totalMealsEveryone : context.l10n.myTotalMeals,
                          style: AppType.label.copyWith(color: p.textSecondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          typeIds
                              .map((id) => '${mealName(context, byType[id]!.$1)} ${formatQuantity(byType[id]!.$2)}')
                              .join(', '),
                          style: AppType.secondary.copyWith(color: p.textSecondary),
                        ),
                        if (fixed > 0)
                          Text(
                            context.l10n.fixedCommaRequested(formatQuantity(fixed), formatQuantity(total - fixed)),
                            style: AppType.secondary.copyWith(color: p.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.x3),
                  Text(
                    formatQuantity(total),
                    style: AppType.title.tabular.copyWith(fontSize: 28, color: p.textPrimary),
                  ),
                ],
              ),
            ),
          ];

          for (final (day, items) in _byDay(list, (m) => m.mealDate)) {
            children.add(GroupLabel(formatRelativeDay(day, today), trailing: formatQuantity(sum(items))));
            for (final m in items) {
              children
                ..add(const Divider())
                ..add(_DailyMealRow(meal: m, showName: isAdmin));
            }
            children.add(const Divider());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.fabClearance),
            children: children,
          );
        },
      ),
    );
  }
}

class _DailyMealRow extends StatelessWidget {
  const _DailyMealRow({required this.meal, required this.showName});

  final DailyMeal meal;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final m = meal;
    final split = m.fixedQuantity > 0
        ? (m.manualQuantity > 0
              ? context.l10n.fixedPlusRequested(formatQuantity(m.fixedQuantity), formatQuantity(m.manualQuantity))
              : context.l10n.fixedCap)
        : null;
    final caption = [if (showName) mealName(context, m.mealType), if (split != null) split].join(', ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.x3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showName ? m.userName : mealName(context, m.mealType),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
                ),
                if (caption.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(caption, style: AppType.secondary.copyWith(color: p.textSecondary)),
                ],
              ],
            ),
          ),
          const SizedBox(width: Space.x3),
          Text(formatQuantity(m.quantity), style: AppType.bodyStrong.tabular.copyWith(color: p.textPrimary)),
        ],
      ),
    );
  }
}
