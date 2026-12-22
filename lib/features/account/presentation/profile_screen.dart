import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/validators.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/data/auth_repository.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  bool _busy = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authControllerProvider);
    final user = auth is AuthSignedIn ? auth.user : null;
    _name = TextEditingController(text: user?.name ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final user = await ref.read(authRepositoryProvider).updateProfile(name: _name.text, phone: _phone.text);
      ref.read(authControllerProvider.notifier).updateUser(user);
      if (!mounted) return;
      showSnack(context, context.l10n.profileUpdated);
      context.pop();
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
    final auth = ref.watch(authControllerProvider);
    final email = auth is AuthSignedIn ? auth.user.email : null;
    final banner = _error != null && _error!.fieldErrors.isEmpty
        ? (_error!.kind == ApiErrorKind.conflict ? context.l10n.phoneInUse : _error!.userMessage)
        : null;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profile)),
      body: Form(
        key: _formKey,
        child: FormBody(
          children: [
            if (banner != null) ...[FormErrorBanner(banner), const FieldGap()],
            if (email != null) ...[
              ReadOnlyField(label: context.l10n.email, value: email, helper: context.l10n.emailCantChange),
              const FieldGap(),
            ],
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: context.l10n.fullName),
              validator: (v) =>
                  validateRequired(v, context.l10n.enterYourName) ?? validateMaxLength(v, 100) ?? _server('name'),
            ),
            const FieldGap(),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: context.l10n.phoneOptional,
                hintText: '01711-000000',
                helperText: context.l10n.phoneLoginHelper,
              ),
              validator: (_) => _server('phone'),
            ),
            const FieldGap(large: true),
            PrimaryButton(label: context.l10n.save, busy: _busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).changePassword(currentPassword: _current.text, newPassword: _new.text);
      if (!mounted) return;
      showSnack(context, context.l10n.passwordChanged);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String label, {String? helper}) => InputDecoration(
      labelText: label,
      helperText: helper,
      suffixIcon: IconButton(
        tooltip: _obscure ? context.l10n.showPasswords : context.l10n.hidePasswords,
        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.changePassword)),
      body: Form(
        key: _formKey,
        child: FormBody(
          children: [
            if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
            TextFormField(
              controller: _current,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.password],
              decoration: deco(context.l10n.currentPassword),
              validator: (v) => (v ?? '').isEmpty ? context.l10n.enterCurrentPassword : null,
            ),
            const FieldGap(),
            TextFormField(
              controller: _new,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: deco(context.l10n.newPassword, helper: context.l10n.atLeast8),
              validator: (v) {
                final s = v ?? '';
                if (s.length < 8) return context.l10n.atLeast8;
                if (s.length > 128) return context.l10n.vMaxChars(128);
                if (s == _current.text) return context.l10n.chooseDifferentPassword;
                return null;
              },
            ),
            const FieldGap(),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              decoration: deco(context.l10n.confirmNewPassword),
              validator: (v) => v != _new.text ? context.l10n.passwordsDontMatch : null,
            ),
            const FieldGap(large: true),
            PrimaryButton(label: context.l10n.changePassword, busy: _busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
