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
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/money/data/money_repository.dart';
import 'package:hostel_meal/features/money/domain/money_models.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Add ([expenseId] null) or edit an expense. Admins only.
class ExpenseFormScreen extends ConsumerWidget {
  const ExpenseFormScreen({super.key, required this.hostelId, this.expenseId, this.initialDate});

  final int hostelId;
  final DateTime? initialDate;
  final int? expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (expenseId == null) return _ExpenseForm(hostelId: hostelId, initialDate: initialDate);
    final args = (hostelId: hostelId, id: expenseId!);
    final existing = ref.watch(expenseProvider(args));
    return existing.when(
      data: (e) => _ExpenseForm(hostelId: hostelId, existing: e),
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.expense)),
        body: ErrorView(error: e, onRetry: () => ref.invalidate(expenseProvider(args))),
      ),
    );
  }
}

class _ExpenseForm extends ConsumerStatefulWidget {
  const _ExpenseForm({required this.hostelId, this.existing, this.initialDate});

  final int hostelId;
  final DateTime? initialDate;
  final Expense? existing;

  @override
  ConsumerState<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends ConsumerState<_ExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.existing == null ? '' : widget.existing!.amount.toStringAsFixed(2),
  );
  late final _description = TextEditingController(text: widget.existing?.description ?? '');
  late int? _categoryId = widget.existing?.categoryId;
  late DateTime _date = widget.existing?.expenseDate ?? widget.initialDate ?? DhakaClock().today();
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
        await repo.updateExpense(
          widget.hostelId,
          widget.existing!.id,
          categoryId: _categoryId!,
          amount: parseDecimal(_amount.text)!,
          date: _date,
          description: _description.text,
        );
      } else {
        await repo.createExpense(
          widget.hostelId,
          categoryId: _categoryId!,
          amount: parseDecimal(_amount.text)!,
          date: _date,
          description: _description.text,
        );
      }
      refreshAfterWrite(ref);
      if (!mounted) return;
      showSnack(context, _isEdit ? context.l10n.expenseUpdated : context.l10n.expenseAdded);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final e = widget.existing!;
    final ok = await confirmDialog(
      context,
      title: context.l10n.deleteExpenseQ,
      message: context.l10n.deleteExpenseMessage(e.category, formatMoney(e.amount), formatDate(e.expenseDate)),
      confirmLabel: context.l10n.delete,
      destructive: true,
    );
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await ref.read(moneyRepositoryProvider).deleteExpense(widget.hostelId, e.id);
      refreshAfterWrite(ref);
      if (!mounted) return;
      showSnack(context, context.l10n.expenseDeleted);
      context.pop();
    } on ApiException catch (err) {
      if (mounted) setState(() => _error = err.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(expenseCategoriesProvider);
    final today = DhakaClock().today();
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? context.l10n.editExpense : context.l10n.addExpense)),
      body: AsyncValueView(
        value: categories,
        onRetry: () => ref.invalidate(expenseCategoriesProvider),
        data: (all) {
          // Active categories, plus the current one when editing (an inactive category may be kept).
          final options = all.where((c) => c.isActive || c.id == widget.existing?.categoryId).toList();
          return Form(
            key: _formKey,
            child: FormBody(
              children: [
                if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
                AmountField(controller: _amount, autofocus: !_isEdit),
                const FieldGap(large: true),
                ChoiceField<int>(
                  label: context.l10n.category,
                  options: [
                    for (final c in options) Choice(c.id, c.name, note: c.isActive ? null : context.l10n.inactive),
                  ],
                  value: _categoryId,
                  onChanged: (v) => setState(() => _categoryId = v),
                  validator: (v) => v == null ? context.l10n.chooseCategory : null,
                ),
                const FieldGap(large: true),
                DayStrip(
                  label: context.l10n.date,
                  value: _date,
                  anchor: today,
                  backwards: true,
                  firstDate: DateTime(2000),
                  lastDate: today, // no future dates
                  onChanged: (d) => setState(() => _date = d),
                ),
                const FieldGap(large: true),
                TextFormField(
                  controller: _description,
                  maxLines: 2,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: context.l10n.noteOptional,
                    hintText: context.l10n.expenseNoteHint,
                  ),
                  validator: (v) => validateMaxLength(v, 500),
                ),
                const SizedBox(height: Space.x8),
                PrimaryButton(
                  label: _isEdit ? context.l10n.saveChanges : context.l10n.addExpense,
                  busy: _busy,
                  onPressed: _save,
                ),
                if (_isEdit) ...[
                  const SizedBox(height: Space.x2),
                  DestructiveTextButton(label: context.l10n.deleteExpense, onPressed: _busy ? null : _delete),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
