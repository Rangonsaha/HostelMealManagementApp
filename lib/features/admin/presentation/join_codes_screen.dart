import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Admin: issue, list and revoke joining codes. A new code is shown exactly once.
class JoinCodesScreen extends ConsumerWidget {
  const JoinCodesScreen({super.key, required this.hostelId});

  final int hostelId;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<_NewCodeInput>(context: context, builder: (_) => const _NewCodeDialog());
    if (input == null || !context.mounted) return;
    try {
      final created = await ref
          .read(hostelsRepositoryProvider)
          .createJoinCode(hostelId, label: input.label, maxUses: input.maxUses, lifetimeHours: input.hours);
      ref.invalidate(joinCodesProvider(hostelId));
      if (context.mounted) await _showCodeOnce(context, created);
    } on ApiException catch (e) {
      if (context.mounted) {
        showSnack(
          context,
          e.kind == ApiErrorKind.unavailable ? context.l10n.joinUnavailable : e.userMessage,
          error: true,
        );
      }
    }
  }

  Future<void> _revoke(BuildContext context, WidgetRef ref, JoinCode code) async {
    final ok = await confirmDialog(
      context,
      title: context.l10n.revokeCodeQ,
      message: context.l10n.revokeCodeMessage(code.label ?? context.l10n.thisCode),
      confirmLabel: context.l10n.revoke,
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(hostelsRepositoryProvider).revokeJoinCode(hostelId, code.id);
      ref.invalidate(joinCodesProvider(hostelId));
      if (context.mounted) showSnack(context, context.l10n.codeRevokedSnack);
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.userMessage, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codes = ref.watch(joinCodesProvider(hostelId));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.joiningCodes)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.newCode),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(joinCodesProvider(hostelId).future),
        child: AsyncValueView<List<JoinCode>>(
          value: codes,
          onRetry: () => ref.invalidate(joinCodesProvider(hostelId)),
          loading: (_) => const Padding(
            padding: EdgeInsets.symmetric(horizontal: Space.page),
            child: SkeletonRows(count: 4),
          ),
          data: (list) {
            if (list.isEmpty) {
              return ScrollableFill(
                child: EmptyView(
                  icon: Icons.vpn_key_outlined,
                  title: context.l10n.noJoiningCodes,
                  message: context.l10n.noJoiningCodesMessage,
                ),
              );
            }
            final active = list.where((c) => c.isActive).toList();
            final past = list.where((c) => !c.isActive).toList();
            Widget group(String title, List<JoinCode> items, {bool first = false}) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GroupLabel(title, first: first),
                LedgerGroup(
                  children: [for (final c in items) _CodeRow(code: c, onRevoke: () => _revoke(context, ref, c))],
                ),
              ],
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.fabClearance),
              children: [
                if (active.isNotEmpty) group(context.l10n.codeGroupActive, active, first: true),
                if (past.isNotEmpty) group(context.l10n.codeGroupPast, past, first: active.isEmpty),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CodeRow extends StatelessWidget {
  const _CodeRow({required this.code, required this.onRevoke});

  final JoinCode code;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = code;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.x3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.label ?? context.l10n.codeNumber(c.id),
                  style: AppType.body.copyWith(
                    color: c.isActive ? p.textPrimary : p.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c.isActive
                      ? context.l10n.codeUsageExpires(c.useCount, c.maxUses, formatTimestamp(c.expiresAt))
                      : context.l10n.codeUsageExpired(c.useCount, c.maxUses, formatTimestamp(c.expiresAt)),
                  style: AppType.secondary.tabular.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.x2),
          if (c.isActive)
            TextButton(
              onPressed: onRevoke,
              style: TextButton.styleFrom(foregroundColor: p.error),
              child: Text(context.l10n.revoke),
            )
          else
            StatusChip(c.statusLabel, color: p.textSecondary),
        ],
      ),
    );
  }
}

Future<void> _showCodeOnce(BuildContext context, JoinCodeCreated created) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final p = context.palette;
      return AlertDialog(
        title: Text(context.l10n.newJoiningCode),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: Space.x5, horizontal: Space.x3),
              decoration: BoxDecoration(
                color: p.background,
                borderRadius: BorderRadius.circular(Radii.sm),
                border: Border.all(color: p.divider),
              ),
              child: SelectableText(
                created.code,
                textAlign: TextAlign.center,
                style: AppType.title.tabular.copyWith(fontSize: 24, letterSpacing: 3, color: p.textPrimary),
              ),
            ),
            const SizedBox(height: Space.x3),
            Text(
              context.l10n.codeCanBeUsed(created.maxUses, formatTimestamp(created.expiresAt)),
              style: AppType.secondary.copyWith(color: p.textSecondary),
            ),
            const SizedBox(height: Space.x3),
            WarningBanner(context.l10n.codeShownOnce),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: created.code));
              if (context.mounted) showSnack(context, context.l10n.codeCopied);
            },
            icon: const Icon(Icons.copy_outlined, size: 20),
            label: Text(context.l10n.copy),
          ),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.done)),
        ],
      );
    },
  );
}

class _NewCodeInput {
  const _NewCodeInput(this.label, this.maxUses, this.hours);
  final String? label;
  final int maxUses;
  final int hours;
}

class _NewCodeDialog extends StatefulWidget {
  const _NewCodeDialog();

  @override
  State<_NewCodeDialog> createState() => _NewCodeDialogState();
}

class _NewCodeDialogState extends State<_NewCodeDialog> {
  final _label = TextEditingController();
  int _maxUses = 1;
  int _hours = 48;

  static const _lifetimes = [24, 48, 72, 168];

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.newJoiningCode),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _label,
              maxLength: 100,
              decoration: InputDecoration(labelText: context.l10n.labelOptional, hintText: context.l10n.labelHint),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(context.l10n.numberOfUses)),
                IconButton(
                  onPressed: _maxUses > 1 ? () => setState(() => _maxUses--) : null,
                  tooltip: context.l10n.fewerUses,
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    formatCount(_maxUses),
                    textAlign: TextAlign.center,
                    style: AppType.heading.tabular.copyWith(color: context.palette.textPrimary),
                  ),
                ),
                IconButton(
                  onPressed: _maxUses < 50 ? () => setState(() => _maxUses++) : null,
                  tooltip: context.l10n.moreUses,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              isExpanded: true,
              initialValue: _hours,
              decoration: InputDecoration(labelText: context.l10n.validFor),
              items: [
                for (final h in _lifetimes) DropdownMenuItem(value: h, child: Text(context.l10n.daysCount(h ~/ 24))),
              ],
              onChanged: (v) => setState(() => _hours = v ?? 48),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
        FilledButton(
          onPressed: () =>
              Navigator.of(context)
                  .pop(_NewCodeInput(_label.text.trim().isEmpty ? null : _label.text.trim(), _maxUses, _hours)),
          child: Text(context.l10n.create),
        ),
      ],
    );
  }
}
