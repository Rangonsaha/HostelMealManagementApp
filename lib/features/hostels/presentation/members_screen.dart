import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:hostel_meal/features/admin/presentation/member_admin_sheet.dart';
import 'package:hostel_meal/features/reports/data/reports_repository.dart';
import 'package:hostel_meal/features/reports/domain/report_models.dart';
import 'package:hostel_meal/features/reports/presentation/reports_screen.dart' show balanceColor, balanceLabel;
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Hostel members. Admins also see each member's meals and balance for this month,
/// with the amount still to collect at the top.
class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key, required this.hostelId});

  final int hostelId;

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  bool _includeInactive = false;

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isHostelAdminProvider(widget.hostelId));
    final args = (hostelId: widget.hostelId, includeInactive: isAdmin && _includeInactive);
    final members = ref.watch(hostelMembersProvider(args));
    final billQuery = (hostelId: widget.hostelId, month: YearMonth.current());
    // Only admins see other members' bills; for members the list stays names and roles.
    final bill = isAdmin ? ref.watch(billingProvider(billQuery)).value : null;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.members)),
      body: RefreshIndicator(
        onRefresh: () {
          if (isAdmin) ref.invalidate(billingProvider(billQuery));
          return ref.refresh(hostelMembersProvider(args).future);
        },
        child: AsyncValueView<List<HostelMember>>(
          value: members,
          onRetry: () => ref.invalidate(hostelMembersProvider(args)),
          loading: (_) => const Padding(
            padding: EdgeInsets.symmetric(horizontal: Space.page),
            child: SkeletonRows(count: 6),
          ),
          data: (list) {
            final billing = {for (final m in bill?.members ?? const <BillingMember>[]) m.userId: m};
            final owing = billing.values.where((m) => m.owes).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x8),
              children: [
                if (isAdmin) ...[
                  if (owing.isNotEmpty) _Outstanding(members: owing),
                  SwitchRow(
                    title: context.l10n.showFormerMembers,
                    value: _includeInactive,
                    onChanged: (v) => setState(() => _includeInactive = v),
                  ),
                ],
                if (list.isEmpty)
                  InlineEmpty(context.l10n.noMembers)
                else
                  LedgerGroup(
                    children: [
                      for (final m in list)
                        _MemberTile(
                          member: m,
                          bill: billing[m.userId],
                          showContact: isAdmin,
                          onTap: isAdmin ? () => showMemberAdminSheet(context, widget.hostelId, m) : null,
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Outstanding extends StatelessWidget {
  const _Outstanding({required this.members});

  final List<BillingMember> members;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final total = members.fold<double>(0, (s, m) => s + m.balance);
    return Padding(
      padding: const EdgeInsets.only(top: Space.x2, bottom: Space.x1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.stillToCollectThisMonth, style: AppType.label.copyWith(color: p.textSecondary)),
                const SizedBox(height: 2),
                Text(
                  context.l10n.fromMembers(members.length),
                  style: AppType.secondary.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          Text(formatMoney(total), style: AppType.title.tabular.copyWith(fontSize: 24, color: p.error)),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, required this.bill, required this.showContact, this.onTap});

  final HostelMember member;
  final BillingMember? bill;
  final bool showContact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final m = member;
    final b = bill;
    final details = [
      if (b != null) context.l10n.mealsCount(formatQuantity(b.meals)),
      if (m.fixedMealTypeId != null && m.fixedMealQuantity != null)
        context.l10n.fixedPerDay(formatQuantity(m.fixedMealQuantity!)),
      if (showContact && m.phone != null) m.phone!,
      if (showContact && m.phone == null && m.email != null) m.email!,
    ];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x3),
        child: Row(
          children: [
            MemberAvatar(m.name),
            const SizedBox(width: Space.x3),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          m.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.body.copyWith(
                            color: m.isActive ? p.textPrimary : p.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (m.isAdmin) ...[const SizedBox(width: Space.x2), StatusChip(context.l10n.admin)],
                      if (!m.isActive) ...[
                        const SizedBox(width: Space.x2),
                        StatusChip(context.l10n.former, color: p.textSecondary),
                      ],
                    ],
                  ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      details.join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.secondary.tabular.copyWith(color: p.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (b != null) ...[
              const SizedBox(width: Space.x3),
              // Amounts shrink to fit instead of being cut off.
              Flexible(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      balanceLabel(b),
                      maxLines: 1,
                      style: AppType.bodyStrong.tabular.copyWith(color: balanceColor(context, b), fontSize: 14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
