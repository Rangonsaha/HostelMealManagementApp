import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            language: Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en',
          );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e);
        _formKey.currentState!.validate(); // show server field errors
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _serverError(String field) {
    final messages = _error?.errorsFor(field) ?? const [];
    return messages.isEmpty ? null : messages.first;
  }

  @override
  Widget build(BuildContext context) {
    final bannerMessage = _error != null && _error!.fieldErrors.isEmpty ? _error!.userMessage : null;

    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.go('/login'))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(Space.x6, Space.x2, Space.x6, Space.x8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ScreenIntro(title: context.l10n.createAccount, message: context.l10n.registerIntro),
                      const SizedBox(height: Space.x6),
                      if (bannerMessage != null) ...[FormErrorBanner(bannerMessage), const FieldGap()],
                      TextFormField(
                        key: const Key('register.name'),
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(labelText: context.l10n.fullName),
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return context.l10n.enterYourName;
                          if (s.length > 100) return context.l10n.vMaxChars(100);
                          return _serverError('name');
                        },
                      ),
                      const FieldGap(),
                      TextFormField(
                        key: const Key('register.email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(labelText: context.l10n.email),
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return context.l10n.enterYourEmail;
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) return 'Enter a valid email';
                          return _serverError('email');
                        },
                      ),
                      const FieldGap(),
                      TextFormField(
                        key: const Key('register.password'),
                        controller: _password,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: context.l10n.password,
                          helperText: context.l10n.atLeast8,
                          suffixIcon: IconButton(
                            tooltip: _obscure ? context.l10n.showPassword : context.l10n.hidePassword,
                            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) {
                          final s = v ?? '';
                          if (s.length < 8) return context.l10n.atLeast8;
                          if (s.length > 128) return context.l10n.vMaxChars(128);
                          return _serverError('password');
                        },
                      ),
                      const FieldGap(),
                      TextFormField(
                        key: const Key('register.confirm'),
                        controller: _confirm,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(labelText: context.l10n.confirmPassword),
                        validator: (v) => v != _password.text ? context.l10n.passwordsDontMatch : null,
                      ),
                      const FieldGap(large: true),
                      PrimaryButton(
                        key: const Key('register.submit'),
                        label: context.l10n.createAccount,
                        busy: _busy,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _busy ? null : () => context.go('/login'),
                        child: Text(context.l10n.haveAccountLogIn),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
