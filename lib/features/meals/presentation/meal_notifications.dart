import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/reports/data/reports_repository.dart';
import 'package:hostel_meal/features/meals/data/meal_notifications.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';

String _details(BuildContext context, MealRequest r) =>
    '${mealName(context, r.mealType)} × ${formatQuantity(r.quantity)}  ·  ${formatDate(r.mealDate)}';

String _headline(BuildContext context, MealInbox inbox, List<MealRequest> items) {
  final l = context.l10n;
  if (inbox.isAdmin) {
    return items.length == 1 ? l.newMealRequest(items.first.userName) : l.requestsWaiting(items.length);
  }
  return items.length == 1 ? l.requestApproved : l.mealsApproved(formatCount(items.length));
}

/// One foreground listener across all hostel tabs. The first successful fetch
/// populates the bell; only subsequent arrivals interrupt the current screen.
class MealAlertMonitor extends ConsumerStatefulWidget {
  const MealAlertMonitor({super.key, required this.inbox, required this.child});

  final MealInbox inbox;
  final Widget child;

  @override
  ConsumerState<MealAlertMonitor> createState() => _MealAlertMonitorState();
}

class _MealAlertMonitorState extends ConsumerState<MealAlertMonitor> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  Map<int, DateTime>? _previous;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _timer?.cancel();
        if (state == AppLifecycleState.resumed) {
          _poll();
          _start();
        }
      },
    );
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) _start();
  }

  void _start() => _timer = Timer.periodic(const Duration(seconds: 30), (_) => _poll());

  void _poll() {
    if (ref.read(todayProvider) != DhakaClock().today()) {
      ref.invalidate(todayProvider);
    } else if (!ref.read(mealAlertsProvider(widget.inbox)).isLoading) {
      refreshMealAlerts(ref, widget.inbox);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inbox = widget.inbox;
    ref.listen(mealAlertsProvider(inbox), (_, next) {
      final items = next.asData?.value;
      if (items == null) return;
      final previous = _previous;
      _previous = {for (final r in items) r.id: inbox.eventTime(r)};
      if (previous == null) return;

      final added = items.where((r) => previous[r.id] != inbox.eventTime(r)).toList();
      if (!inbox.isAdmin && (added.isNotEmpty || previous.length != items.length)) {
        // A decision made on another device also changes the visible bookings,
        // bill and request status. Refresh only the affected views.
        ref.invalidate(dailyMealsProvider);
        ref.invalidate(billingProvider);
        ref.invalidate(mealSummaryProvider);
        ref.invalidate(mealRequestsProvider(inbox.upcomingPending(ref.read(todayProvider))));
        for (final month in added.map((r) => YearMonth(r.mealDate.year, r.mealDate.month)).toSet()) {
          ref.invalidate(
            mealRequestsProvider((
              hostelId: inbox.hostelId,
              from: month.first,
              to: month.last,
              userId: inbox.userId,
              status: null,
            )),
          );
        }
      }
      if (added.isEmpty || _timer?.isActive != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            [_headline(context, inbox, added), if (added.length == 1) _details(context, added.first)].join('\n'),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    });
    return widget.child;
  }
}

void _openRequests(BuildContext context, MealInbox inbox, MealRequest request) {
  final filter = inbox.isAdmin ? 'tab=approvals' : 'date=${formatApiDate(request.mealDate)}';
  context.go('/h/${inbox.hostelId}/meals?$filter');
}

class MealBell extends ConsumerWidget {
  const MealBell({super.key, required this.inbox});
  final MealInbox inbox;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadMealsProvider(inbox));
    return IconButton(
      tooltip: context.l10n.mealNotifications,
      icon: Badge(
        isLabelVisible: unread.isNotEmpty,
        label: Text(formatCount(unread.length)),
        child: const Icon(Icons.notifications_none_rounded, size: 26),
      ),
      onPressed: () => _showNotifications(context, ref, inbox),
    );
  }
}

/// Pending work stays visible for an admin even after the bell has been read.
class MealNotice extends ConsumerWidget {
  const MealNotice({super.key, required this.inbox});
  final MealInbox inbox;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final alerts = ref.watch(mealAlertsProvider(inbox));
    if (alerts.hasError) {
      return InlineError(error: alerts.error!, onRetry: () => refreshMealAlerts(ref, inbox));
    }
    final items = inbox.isAdmin ? alerts.value ?? const <MealRequest>[] : ref.watch(unreadMealsProvider(inbox));
    if (items.isEmpty) return const SizedBox.shrink();
    final color = inbox.isAdmin ? p.pending : p.primary;
    return Padding(
      padding: const EdgeInsets.only(top: Space.x3),
      child: Material(
        color: inbox.isAdmin ? p.pendingSoft : p.primarySoft,
        borderRadius: BorderRadius.circular(Radii.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (!inbox.isAdmin && items.length > 1) {
              _showNotifications(context, ref, inbox);
              return;
            }
            ref.read(lastReadProvider(inbox).notifier).markRead(items);
            _openRequests(context, inbox, items.first);
          },
          child: Padding(
            padding: const EdgeInsets.all(Space.x3),
            child: Row(
              children: [
                Icon(inbox.isAdmin ? Icons.pending_actions_rounded : Icons.check_circle_outline_rounded, color: color),
                const SizedBox(width: Space.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        inbox.isAdmin ? context.l10n.requestsWaiting(items.length) : _headline(context, inbox, items),
                        style: AppType.bodyStrong.copyWith(color: color),
                      ),
                      if (items.length == 1)
                        Text(
                          [if (inbox.isAdmin) items.first.userName, _details(context, items.first)].join('  ·  '),
                          style: AppType.secondary.copyWith(color: color),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showNotifications(BuildContext context, WidgetRef ref, MealInbox inbox) async {
  final items = ref.read(mealAlertsProvider(inbox)).value;
  if (items != null) ref.read(lastReadProvider(inbox).notifier).markRead(items);
  final selected = await showModalBottomSheet<MealRequest>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .72),
        child: Consumer(
          builder: (context, ref, _) {
            ref.listen(mealAlertsProvider(inbox), (_, next) {
              final shown = next.asData?.value;
              if (shown != null) ref.read(lastReadProvider(inbox).notifier).markRead(shown);
            });
            final alerts = ref.watch(mealAlertsProvider(inbox));
            final list = alerts.value;
            final l = context.l10n;
            return Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.mealNotifications, style: AppType.title),
                  const SizedBox(height: Space.x3),
                  if (alerts.hasError)
                    InlineError(error: alerts.error!, onRetry: () => refreshMealAlerts(ref, inbox))
                  else if (list == null)
                    const SkeletonRows(count: 2)
                  else if (list.isEmpty)
                    InlineEmpty(inbox.isAdmin ? l.noMealsWaiting : l.noMealNotifications)
                  else ...[
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, i) {
                          final r = list[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              inbox.isAdmin ? Icons.pending_actions_rounded : Icons.check_circle_outline_rounded,
                              color: inbox.isAdmin ? context.palette.pending : context.palette.primary,
                            ),
                            title: Text(_headline(context, inbox, [r])),
                            subtitle: Text(_details(context, r)),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(sheet).pop(r),
                          );
                        },
                      ),
                    ),
                    if (inbox.isAdmin)
                      FilledButton(onPressed: () => Navigator.of(sheet).pop(list.first), child: Text(l.reviewRequests)),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
  if (selected != null && context.mounted) _openRequests(context, inbox, selected);
}
