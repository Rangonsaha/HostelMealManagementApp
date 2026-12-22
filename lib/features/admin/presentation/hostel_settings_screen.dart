import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/validators.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';

/// Admin: edit hostel details and the hostel-wide fixed-meal setting.
class HostelSettingsScreen extends ConsumerWidget {
  const HostelSettingsScreen({super.key, required this.hostelId});

  final int hostelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(hostelDetailProvider(hostelId));
    return detail.when(
      data: (h) => _SettingsForm(hostel: h),
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.hostelSettings)),
        body: ErrorView(error: e, onRetry: () => ref.invalidate(hostelDetailProvider(hostelId))),
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.hostel});

  final HostelDetail hostel;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.hostel.name);
  late final _address = TextEditingController(text: widget.hostel.address ?? '');
  late final _phone = TextEditingController(text: widget.hostel.phone ?? '');
  late final _qty = TextEditingController(
    text: widget.hostel.fixedMealQuantity > 0 ? formatQuantity(widget.hostel.fixedMealQuantity) : '1',
  );
  late bool _fixed = widget.hostel.fixedMealEnabled;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    _qty.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(hostelsRepositoryProvider)
          .update(
            widget.hostel.id,
            name: _name.text,
            address: _address.text,
            phone: _phone.text,
            fixedMealEnabled: _fixed,
            // The API requires the field; when fixed meals are off the stored quantity is kept as is.
            fixedMealQuantity: _fixed ? parseDecimal(_qty.text)! : widget.hostel.fixedMealQuantity,
          );
      ref.invalidate(hostelDetailProvider(widget.hostel.id));
      ref.invalidate(myHostelsProvider);
      if (!mounted) return;
      showSnack(context, context.l10n.hostelUpdated);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.hostelSettings)),
      body: Form(
        key: _formKey,
        child: FormBody(
          children: [
            if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: context.l10n.hostelName),
              validator: (v) => validateRequired(v, context.l10n.enterHostelName) ?? validateMaxLength(v, 100),
            ),
            const FieldGap(),
            TextFormField(
              controller: _address,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: context.l10n.address),
            ),
            const FieldGap(),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: context.l10n.phone),
            ),
            SectionHeader(context.l10n.mealsServed),
            Text(
              servedMealTypes(
                ref.watch(mealTypesProvider).value ?? const [],
                widget.hostel.mealTypeIds,
              ).map((t) => mealName(context, t.name)).join(', '),
            ),
            const SizedBox(height: Space.x1),
            Text(context.l10n.mealsCannotChange, style: Theme.of(context).textTheme.bodySmall),
            SectionHeader(context.l10n.fixedMeals),
            const Divider(),
            SwitchRow(
              title: context.l10n.useFixedMeals,
              subtitle: context.l10n.useFixedMealsSubtitle,
              value: _fixed,
              onChanged: (v) => setState(() => _fixed = v),
            ),
            if (_fixed) ...[
              const SizedBox(height: Space.x2),
              QuantityField(controller: _qty, label: context.l10n.fixedMealsPerDay),
            ],
            const FieldGap(large: true),
            PrimaryButton(label: context.l10n.save, busy: _busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
