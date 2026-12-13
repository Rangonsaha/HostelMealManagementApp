import 'package:material_ui/material_ui.dart';

import 'l10n.dart';

enum ApiErrorKind {
  validation, // 400
  unauthorized, // 401
  forbidden, // 403
  notFound, // 404
  conflict, // 409
  rateLimited, // 429
  unavailable, // 503
  server, // other 5xx
  network, // no connection / timeout
  unknown,
}

/// The tabs inside a hostel. The order matches the bottom navigation bar.
enum HostelTab {
  home('home', Icons.home_outlined, Icons.home_outlined),
  meals('meals', Icons.restaurant_outlined, Icons.restaurant_outlined),
  money('money', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_outlined),
  reports('reports', Icons.insert_chart_outlined_rounded, Icons.insert_chart_outlined_rounded),
  more('more', Icons.more_horiz_rounded, Icons.more_horiz_rounded);

  const HostelTab(this.segment, this.icon, this.selectedIcon);

  final String segment;

  String get label {
    final l = currentL10n();
    return switch (this) {
      HostelTab.home => l.tabHome,
      HostelTab.meals => l.tabMeals,
      HostelTab.money => l.tabMoney,
      HostelTab.reports => l.tabReports,
      HostelTab.more => l.tabMore,
    };
  }

  final IconData icon;
  final IconData selectedIcon;

  static HostelTab fromLocation(String location) {
    final segments = Uri.parse(location).pathSegments;
    final s = segments.length >= 3 ? segments[2] : '';
    return HostelTab.values.firstWhere((t) => t.segment == s, orElse: () => HostelTab.home);
  }
}

enum MealRequestStatus {
  pending,
  approved,
  rejected,
  cancelled;

  static MealRequestStatus parse(String s) =>
      MealRequestStatus.values.firstWhere((v) => v.name == s.toLowerCase(), orElse: () => MealRequestStatus.pending);

  String get label {
    final l = currentL10n();
    return switch (this) {
      MealRequestStatus.pending => l.statusPending,
      MealRequestStatus.approved => l.statusApproved,
      MealRequestStatus.rejected => l.statusRejected,
      MealRequestStatus.cancelled => l.statusCancelled,
    };
  }
}
