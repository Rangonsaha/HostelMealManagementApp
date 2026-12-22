import 'package:hostel_meal/core/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

// Use the tab's context above its inner Scaffold to open the shell drawer.
Widget hostelMenuButton(BuildContext context) {
  final p = context.palette;
  return Center(
    child: IconButton(
      tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      style: IconButton.styleFrom(
        backgroundColor: p.primarySoft,
        foregroundColor: p.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () => Scaffold.of(context).openDrawer(),
      icon: const Icon(Icons.menu_rounded),
    ),
  );
}
