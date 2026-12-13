import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/typography.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/language.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../core/widgets/ledger.dart';
import '../../../core/widgets/rows.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../hostels/data/hostels_repository.dart';
import '../../../core/l10n.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key, required this.hostelId});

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

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.tabMore)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x8),
        children: [
          if (user != null)
            InkWell(
              onTap: () => context.push('/account/profile'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.x3),
                child: Row(
                  children: [
                    MemberAvatar(user.name, size: 48),
                    const SizedBox(width: Space.x4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: AppType.heading.copyWith(color: p.textPrimary)),
                          const SizedBox(height: 2),
                          Text(
                            [if (user.email != null) user.email!, if (user.phone != null) user.phone!].join(', '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.secondary.copyWith(color: p.textSecondary),
                          ),
                          if (hostel != null) ...[
                            const SizedBox(height: Space.x1),
                            Text(
                              context.l10n.roleOf(
                                hostel.yourRole == 'admin' ? context.l10n.admin : context.l10n.member,
                                hostel.name,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.caption.copyWith(color: p.textSecondary),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.textTertiary),
                  ],
                ),
              ),
            ),
          SectionHeader(hostel?.name ?? context.l10n.hostel, top: Space.x4),
          LedgerGroup(
            children: [
              NavRow(
                icon: Icons.groups_outlined,
                title: context.l10n.members,
                subtitle: isAdmin ? context.l10n.membersSubtitle : null,
                onTap: () => context.push('/h/$hostelId/members'),
              ),
            ],
          ),
          if (isAdmin) ...[
            SectionHeader(context.l10n.admin),
            LedgerGroup(
              children: [
                NavRow(
                  icon: Icons.vpn_key_outlined,
                  title: context.l10n.joiningCodes,
                  subtitle: context.l10n.inviteNewMembers,
                  onTap: () => context.push('/h/$hostelId/join-codes'),
                ),
                NavRow(
                  icon: Icons.event_repeat_outlined,
                  title: context.l10n.generateFixedMeals,
                  subtitle: context.l10n.generateFixedMealsSubtitle,
                  onTap: () => context.push('/h/$hostelId/fixed-meals'),
                ),
                NavRow(
                  icon: Icons.settings_outlined,
                  title: context.l10n.hostelSettings,
                  subtitle: context.l10n.hostelSettingsSubtitle,
                  onTap: () => context.push('/h/$hostelId/settings'),
                ),
              ],
            ),
          ],
          SectionHeader(context.l10n.account),
          LedgerGroup(
            children: [
              NavRow(
                icon: Icons.person_outline_rounded,
                title: context.l10n.profile,
                onTap: () => context.push('/account/profile'),
              ),
              NavRow(
                icon: Icons.lock_outline_rounded,
                title: context.l10n.changePassword,
                onTap: () => context.push('/account/password'),
              ),
              NavRow(
                icon: Icons.translate_rounded,
                title: context.l10n.language,
                subtitle: currentLanguageLabel(context, ref.watch(languageProvider)),
                onTap: () => showLanguagePicker(context, ref),
              ),
            ],
          ),
          const SizedBox(height: Space.x6),
          LedgerGroup(
            children: [
              if (hostel != null)
                NavRow(
                  icon: Icons.exit_to_app_rounded,
                  title: context.l10n.leaveHostel(hostel.name),
                  destructive: true,
                  onTap: () => _leave(context, ref, hostel.name),
                ),
              NavRow(
                icon: Icons.logout_rounded,
                title: context.l10n.logOut,
                destructive: true,
                onTap: () => _logout(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
