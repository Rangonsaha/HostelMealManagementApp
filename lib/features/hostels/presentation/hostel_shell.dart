import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/features/meals/data/meal_notifications.dart';
import 'package:hostel_meal/features/meals/presentation/meal_notifications.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/presentation/hostel_drawer.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Wraps every tab of one hostel. If the caller is no longer a member (404/403)
/// it offers a way back to the hostel list.
class HostelShell extends ConsumerWidget {
  const HostelShell({super.key, required this.hostelId, required this.location, required this.child});

  final int hostelId;
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(hostelDetailProvider(hostelId));
    final tab = HostelTab.fromLocation(location);

    final error = detail.asError?.error;
    if (error is ApiException && (error.kind == ApiErrorKind.notFound || error.kind == ApiErrorKind.forbidden)) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.hostel)),
        body: EmptyView(
          icon: Icons.no_accounts_outlined,
          title: context.l10n.notMemberTitle,
          message: context.l10n.notMemberMessage,
          action: FilledButton(onPressed: () => context.go('/hostels'), child: Text(context.l10n.continueLabel)),
        ),
      );
    }

    final inbox = ref.watch(mealInboxProvider(hostelId));
    final unread = inbox != null && ref.watch(unreadMealsProvider(inbox).select((items) => items.isNotEmpty));
    return Scaffold(
      drawer: HostelDrawer(hostelId: hostelId),
      body: inbox == null ? child : MealAlertMonitor(key: ValueKey(inbox), inbox: inbox, child: child),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(),
          NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: (i) => context.go('/h/$hostelId/${HostelTab.values[i].segment}'),
            destinations: [
              for (final t in HostelTab.values)
                NavigationDestination(
                  icon: t == HostelTab.home && unread && tab != HostelTab.home
                      ? Badge(child: Icon(t.icon))
                      : Icon(t.icon),
                  selectedIcon: Icon(t.selectedIcon),
                  label: t.label,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
