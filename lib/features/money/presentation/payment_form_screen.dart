import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/validators.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/widgets/date_field.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/common/refresh.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/money/data/money_repository.dart';
import 'package:hostel_meal/features/money/domain/money_models.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Record ([paymentId] null) or edit a member's payment. Admins only.
class PaymentFormScreen extends ConsumerWidget {
  const PaymentFormScreen({super.key, required this.hostelId, this.paymentId, this.initialDate});

  final int hostelId;
  final DateTime? initialDate;
  final int? paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (paymentId == null) return _PaymentForm(hostelId: hostelId, initialDate: initialDate);
    final args = (hostelId: hostelId, id: paymentId!);
    return ref
        .watch(paymentProvider(args))
        .when(
          data: (p) => _PaymentForm(hostelId: hostelId, existing: p),
          loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
          error: (e, _) => Scaffold(
            appBar: AppBar(title: Text(context.l10n.payment)),
            body: ErrorView(error: e, onRetry: () => ref.invalidate(paymentProvider(args))),
          ),
        );
  }
}

class _PaymentForm extends ConsumerStatefulWidget {
  const _PaymentForm({required this.hostelId, this.existing, this.initialDate});

  final int hostelId;
  final DateTime? initialDate;
  final Payment? existing;

  @override
  ConsumerState<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<_PaymentForm> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.existing == null ? '' : widget.existing!.amount.toStringAsFixed(2),
  );
  late final _description = TextEditingController(text: widget.existing?.description ?? '');
  late int? _userId = widget.existing?.userId;
  late DateTime _date = widget.existing?.paymentDate ?? widget.initialDate ?? DhakaClock().today();
  bool _busy = false;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final repo = ref.read(moneyRepositoryProvider);
    try {
      if (_isEdit) {
        await repo.updatePayment(
          widget.hostelId,
          widget.existing!.id,
          amount: parseDecimal(_amount.text)!,
          date: _date,
          description: _description.text,
        );
      } else {
        await repo.createPayment(
          widget.hostelId,
          userId: _userId!,
          amount: parseDecimal(_amount.text)!,
          date: _date,
          description: _description.text,
        );
      }
      refreshAfterWrite(ref);
      if (!mounted) return;
      showSnack(context, _isEdit ? context.l10n.paymentUpdated : context.l10n.paymentRecorded);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final p = widget.existing!;
    final ok = await confirmDialog(
      context,
      title: context.l10n.deletePaymentQ,
      message: context.l10n.deletePaymentMessage(p.userName, formatMoney(p.amount), formatDate(p.paymentDate)),
      confirmLabel: context.l10n.delete,
      destructive: true,
    );
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await ref.read(moneyRepositoryProvider).deletePayment(widget.hostelId, p.id);
      refreshAfterWrite(ref);
      if (!mounted) return;
      showSnack(context, context.l10n.paymentDeleted);
      context.pop();
    } on ApiException catch (err) {
      if (mounted) setState(() => _error = err.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DhakaClock().today();
    // Payers may be active or former members.
    final members = ref.watch(hostelMembersProvider((hostelId: widget.hostelId, includeInactive: true)));
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? context.l10n.editPayment : context.l10n.recordPayment)),
      body: Form(
        key: _formKey,
        child: FormBody(
          children: [
            if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
            if (_isEdit)
              ReadOnlyField(
                label: context.l10n.member,
                value: widget.existing!.userName,
                helper: context.l10n.payerCantChange,
              )
            else
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: _userId,
                decoration: InputDecoration(
                  labelText: context.l10n.member,
                  helperText: members.isLoading ? context.l10n.loadingMembers : null,
                  errorText: members.hasError && !members.hasValue ? errorMessage(members.error!) : null,
                ),
                items: [
                  for (final m in members.asData?.value ?? const [])
                    DropdownMenuItem(
                      value: m.userId,
                      child: Text(m.isActive ? m.name : context.l10n.nameFormer(m.name)),
                    ),
                ],
                onChanged: (v) => setState(() => _userId = v),
                validator: (v) => v == null ? context.l10n.chooseWhoPaid : null,
              ),
            const FieldGap(),
            AmountField(controller: _amount),
            const FieldGap(large: true),
            DayStrip(
              label: context.l10n.date,
              value: _date,
              anchor: today,
              backwards: true,
              firstDate: DateTime(2000),
              lastDate: today,
              onChanged: (d) => setState(() => _date = d),
            ),
            const FieldGap(large: true),
            TextFormField(
              controller: _description,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: context.l10n.noteOptional, hintText: context.l10n.paymentNoteHint),
              validator: (v) => validateMaxLength(v, 500),
            ),
            const SizedBox(height: Space.x8),
            PrimaryButton(
              label: _isEdit ? context.l10n.saveChanges : context.l10n.recordPayment,
              busy: _busy,
              onPressed: _save,
            ),
            if (_isEdit) ...[
              const SizedBox(height: Space.x2),
              DestructiveTextButton(label: context.l10n.deletePayment, onPressed: _busy ? null : _delete),
            ],
          ],
        ),
      ),
    );
  }
}
