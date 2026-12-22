import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/language.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/language_picker.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:material_ui/material_ui.dart';

class HostelDrawer extends ConsumerWidget {
  const HostelDrawer({super.key, required this.hostelId});

  final int hostelId;

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await confirmDialog(
      context,
      title: context.l10n.logOutQ,
      message: context.l10n.logOutMessage,
      confirmLabel: context.l10n.logOut,
    );
    if (ok) await ref.read(authControllerProvider.notifier).logout();
  }

  Future<void> _leave(BuildContext context, WidgetRef ref, String hostelName) async {
    final ok = await confirmDialog(
      context,
      title: context.l10n.leaveHostelQ(hostelName),
      message: context.l10n.leaveMessage,
      confirmLabel: context.l10n.leave,
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(hostelsRepositoryProvider).leave(hostelId);
      ref.invalidate(myHostelsProvider);
      if (context.mounted) {
        showSnack(context, context.l10n.youLeft(hostelName));
        context.go('/hostels');
      }
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.userMessage, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final auth = ref.watch(authControllerProvider);
    final user = auth is AuthSignedIn ? auth.user : null;
    final hostel = ref.watch(hostelDetailProvider(hostelId)).value;
    final isAdmin = ref.watch(isHostelAdminProvider(hostelId));

    final l = context.l10n;
    final hostels = ref.watch(myHostelsProvider).value ?? [];
    void open(String path) {
      Scaffold.of(context).closeDrawer();
      context.push(path);
    }

    Widget item(IconData icon, String label, VoidCallback action, {Color? tint, String? value, bool danger = false}) {
      final color = danger ? p.error : tint ?? p.primary;
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, color: color, size: 21),
        ),
        title: Text(label, style: AppType.body.copyWith(color: danger ? p.error : p.textPrimary)),
        subtitle: value == null ? null : Text(value, style: AppType.secondary.copyWith(color: p.textSecondary)),
        onTap: action,
      );
    }

    final dark = Theme.of(context).brightness == Brightness.dark;
    final blue = dark ? Colors.lightBlue.shade200 : Colors.blue.shade800;
    final purple = dark ? Colors.deepPurple.shade200 : Colors.deepPurple.shade600;
    return Drawer(
      backgroundColor: p.surface,
      child: SafeArea(
          child: ListView(
        padding: const EdgeInsets.all(Space.page),
        children: [
          if (user != null)
            Material(
              color: p.primarySoft,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                leading: MemberAvatar(user.name, size: 46),
                title: Text(user.name, style: AppType.heading, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(user.email ?? user.phone ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Icon(Icons.edit_outlined, size: 20, color: p.primary),
                onTap: () => open('/account/profile'),
              ),
            ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.apartment_rounded, color: p.primary),
            title: Text(hostel?.name ?? l.hostel, style: AppType.heading),
            subtitle: hostels.length > 1 ? Text(l.switchHostel) : null,
            trailing: hostel == null
                ? null
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: p.primarySoft, borderRadius: BorderRadius.circular(10)),
                    child: Text(isAdmin ? l.admin : l.member, style: AppType.caption.copyWith(color: p.primary)),
                  ),
            onTap: hostels.length < 2
                ? null
                : () async {
                    final id = await showModalBottomSheet<int>(
                        context: context,
                        builder: (sheet) => SafeArea(
                                child: ListView(
                              shrinkWrap: true,
                              children: [
                                for (final h in hostels)
                                  ListTile(
                                    title: Text(h.name),
                                    trailing: h.id == hostelId ? const Icon(Icons.check) : null,
                                    onTap: () => Navigator.pop(sheet, h.id),
                                  ),
                              ],
                            )));
                    if (id != null && context.mounted) {
                      Scaffold.of(context).closeDrawer();
                      if (id != hostelId) context.go('/h/$id/home');
                    }
                  },
          ),
          SectionHeader(l.hostelManagement, top: Space.x3),
          item(Icons.groups_outlined, l.members, () => open('/h/$hostelId/members')),
          if (isAdmin) ...[
            item(Icons.qr_code_rounded, l.joiningCodes, () => open('/h/$hostelId/join-codes'), tint: blue),
            item(Icons.room_service_outlined, l.fixedMeals, () => open('/h/$hostelId/fixed-meals'), tint: p.pending),
            item(Icons.settings_outlined, l.hostelSettings, () => open('/h/$hostelId/settings'), tint: purple),
          ],
          const Divider(height: 24),
          SectionHeader(l.account, top: 0),
          item(Icons.language, l.language, () => showLanguagePicker(context, ref),
              value: currentLanguageLabel(context, ref.watch(languageProvider))),
          item(Icons.lock_outline_rounded, l.changePassword, () => open('/account/password'), tint: blue),
          const Divider(height: 24),
          if (hostel != null)
            item(Icons.exit_to_app_rounded, l.leaveHostel(hostel.name), () => _leave(context, ref, hostel.name),
                danger: true),
          item(Icons.logout_rounded, l.logOut, () => _logout(context, ref), danger: true),
        ],
      )),
    );
  }
}
