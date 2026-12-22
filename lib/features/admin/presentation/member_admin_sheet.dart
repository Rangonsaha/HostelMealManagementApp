import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/validators.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/common/refresh.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/core/l10n.dart';

Future<void> showMemberAdminSheet(BuildContext context, int hostelId, HostelMember member) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _MemberAdminSheet(hostelId: hostelId, member: member),
  );
}

/// Admin: change a member's role, active status and fixed meal.
class _MemberAdminSheet extends ConsumerStatefulWidget {
  const _MemberAdminSheet({required this.hostelId, required this.member});

  final int hostelId;
  final HostelMember member;

  @override
  ConsumerState<_MemberAdminSheet> createState() => _MemberAdminSheetState();
}

class _MemberAdminSheetState extends ConsumerState<_MemberAdminSheet> {
  late String _role = widget.member.role;
  late bool _active = widget.member.isActive;
  late int? _fixedTypeId = widget.member.fixedMealTypeId;
  late final _fixedQty = TextEditingController(
    text: widget.member.fixedMealQuantity == null ? '1' : formatQuantity(widget.member.fixedMealQuantity!),
  );
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _fixedQty.dispose();
    super.dispose();
  }

  bool get _membershipChanged => _role != widget.member.role || _active != widget.member.isActive;

  bool get _fixedChanged {
    if (_fixedTypeId != widget.member.fixedMealTypeId) return true;
    if (_fixedTypeId == null) return false;
    return parseDecimal(_fixedQty.text) != widget.member.fixedMealQuantity;
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final me = ref.read(currentUserIdProvider);
    if (widget.member.userId == me && _membershipChanged) {
      final ok = await confirmDialog(
        context,
        title: context.l10n.changeOwnAccessQ,
        message: context.l10n.changeOwnAccessMessage,
        confirmLabel: context.l10n.continueLabel,
        destructive: true,
      );
      if (!ok) return;
    }
    setState(() => _busy = true);
    final repo = ref.read(hostelsRepositoryProvider);
    try {
      if (_membershipChanged) {
        await repo.updateMember(widget.hostelId, widget.member.userId, role: _role, isActive: _active);
      }
      if (_fixedChanged) {
        await repo.updateFixedMeal(
          widget.hostelId,
          widget.member.userId,
          mealTypeId: _fixedTypeId,
          quantity: parseDecimal(_fixedQty.text),
        );
      }
      refreshAfterWrite(ref);
      ref.invalidate(hostelDetailProvider(widget.hostelId));
      ref.invalidate(myHostelsProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      showSnack(context, context.l10n.nameUpdated(widget.member.name));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final m = widget.member;
    // The meals the hostel serves, plus the member's current fixed meal so it still has a label.
    final served = ref.watch(hostelMealTypesProvider(widget.hostelId)).value ?? const <LookupItem>[];
    final all = ref.watch(mealTypesProvider).value ?? const <LookupItem>[];
    final options = all.where((t) => served.any((s) => s.id == t.id) || t.id == m.fixedMealTypeId).toList();
    final contact = [if (m.email != null) m.email!, if (m.phone != null) m.phone!].join(', ');
    // One admin can't demote or deactivate another; your own access and members' stay editable.
    final locked = m.isAdmin && m.userId != ref.watch(currentUserIdProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x5 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  MemberAvatar(m.name, size: 44),
                  const SizedBox(width: Space.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: AppType.heading.copyWith(color: p.textPrimary, fontSize: 18)),
                        if (contact.isNotEmpty)
                          Text(contact, style: AppType.secondary.copyWith(color: p.textSecondary)),
                        if (m.joinedAt != null)
                          Text(
                            context.l10n.joinedOn(formatDate(m.joinedAt!)),
                            style: AppType.secondary.copyWith(color: p.textSecondary),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const FieldGap(large: true),
              if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
              FieldLabel(context.l10n.role),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'member', label: Text(context.l10n.member)),
                  ButtonSegment(value: 'admin', label: Text(context.l10n.admin)),
                ],
                selected: {_role},
                onSelectionChanged: locked ? null : (s) => setState(() => _role = s.first),
              ),
              const SizedBox(height: Space.x2),
              SwitchRow(
                title: context.l10n.activeMember,
                subtitle: _active ? context.l10n.canUseHostel : context.l10n.formerCanOnlySee,
                value: _active,
                onChanged: locked ? null : (v) => setState(() => _active = v),
              ),
              if (locked)
                Padding(
                  padding: const EdgeInsets.only(top: Space.x1),
                  child: Text(context.l10n.otherAdminLocked, style: AppType.secondary.copyWith(color: p.textSecondary)),
                ),
              const Divider(),
              const SizedBox(height: Space.x4),
              FieldLabel(context.l10n.fixedMeal),
              DropdownButtonFormField<int?>(
                isExpanded: true,
                initialValue: _fixedTypeId,
                decoration: InputDecoration(labelText: context.l10n.fixedMealType),
                items: [
                  DropdownMenuItem<int?>(value: null, child: Text(context.l10n.noneOff)),
                  for (final t in options) DropdownMenuItem<int?>(value: t.id, child: Text(t.name)),
                ],
                onChanged: (v) => setState(() => _fixedTypeId = v),
              ),
              if (_fixedTypeId != null) ...[
                const FieldGap(),
                QuantityField(controller: _fixedQty, label: context.l10n.perDay),
              ],
              const FieldGap(large: true),
              PrimaryButton(label: context.l10n.save, busy: _busy, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
