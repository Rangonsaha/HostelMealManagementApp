import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:material_ui/material_ui.dart';

class CreateHostelScreen extends ConsumerStatefulWidget {
  const CreateHostelScreen({super.key});

  @override
  ConsumerState<CreateHostelScreen> createState() => _CreateHostelScreenState();
}

class _CreateHostelScreenState extends ConsumerState<CreateHostelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  /// Ticked meal type ids; null until the meal types load (then every active one is ticked).
  Set<int>? _meals;
  bool _noMealError = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit(List<LookupItem> types) async {
    final meals = _meals ?? const <int>{};
    setState(() {
      _error = null;
      _noMealError = meals.isEmpty;
    });
    final formOk = _formKey.currentState!.validate();
    if (!formOk || meals.isEmpty) return;

    final names = [for (final t in types) if (meals.contains(t.id)) mealName(context, t.name)].join(', ');
    final ok = await confirmDialog(
      context,
      title: context.l10n.confirmMealsTitle,
      message: context.l10n.confirmMealsBody(names),
      confirmLabel: context.l10n.continueLabel,
    );
    if (!ok || !mounted) return;

    setState(() => _busy = true);
    try {
      final hostel = await ref
          .read(hostelsRepositoryProvider)
          .create(name: _name.text, address: _address.text, phone: _phone.text, mealTypeIds: meals.toList()..sort());
      ref.invalidate(myHostelsProvider);
      if (!mounted) return;
      showSnack(context, context.l10n.hostelCreated(hostel.name));
      context.go('/h/${hostel.id}/home');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e);
        _formKey.currentState!.validate();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _server(String field) {
    final m = _error?.errorsFor(field) ?? const [];
    return m.isEmpty ? null : m.first;
  }

  @override
  Widget build(BuildContext context) {
    final banner = _error != null && _error!.fieldErrors.isEmpty ? _error!.userMessage : null;
    final types = ref.watch(mealTypesProvider);
    final active = (types.value ?? const <LookupItem>[]).where((t) => t.isActive).toList();
    if (types.hasValue) _meals ??= {for (final t in active) t.id};
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: FormBody(
          children: [
            ScreenIntro(title: context.l10n.createAHostel, message: context.l10n.createHostelIntro),
            const SizedBox(height: Space.x6),
            if (banner != null) ...[FormErrorBanner(banner), const FieldGap()],
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: context.l10n.hostelName),
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return context.l10n.enterHostelName;
                if (s.length > 100) return context.l10n.vMaxChars(100);
                return _server('name');
              },
            ),
            const FieldGap(),
            TextFormField(
              controller: _address,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: context.l10n.addressOptional),
              validator: (_) => _server('address'),
            ),
            const FieldGap(),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: context.l10n.phoneOptional),
              validator: (_) => _server('phone'),
            ),
            SectionHeader(context.l10n.mealsServed),
            Text(context.l10n.mealsServedHelp, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: Space.x2),
            if (types.hasError)
              InlineError(error: types.error!, onRetry: () => ref.invalidate(mealTypesProvider))
            else if (!types.hasValue)
              const SkeletonRows(count: 3)
            else
              for (final t in active)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(mealName(context, t.name)),
                  value: _meals!.contains(t.id),
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                          if (v ?? false) {
                            _meals!.add(t.id);
                            _noMealError = false;
                          } else {
                            _meals!.remove(t.id);
                          }
                        }),
                ),
            if (_noMealError)
              Text(
                context.l10n.chooseAtLeastOneMeal,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const FieldGap(large: true),
            PrimaryButton(
              label: context.l10n.createHostel,
              busy: _busy,
              onPressed: types.hasValue ? () => _submit(active) : null,
            ),
          ],
        ),
      ),
    );
  }
}
