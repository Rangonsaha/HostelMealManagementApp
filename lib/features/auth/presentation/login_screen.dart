import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/language_picker.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/core/l10n.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).login(login: _login.text, password: _password.text);
      // The router redirects once the state is signed in.
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final notice = auth is AuthSignedOut ? auth.message : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: Space.x6, vertical: Space.x8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(children: [BrandMark(), Spacer(), LanguageToggle()]),
                      const SizedBox(height: Space.x8 + Space.x2),
                      ScreenIntro(title: context.l10n.logIn, message: context.l10n.loginIntro),
                      const SizedBox(height: Space.x6),
                      if (notice != null && _error == null) ...[InfoBanner(notice), const FieldGap()],
                      if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
                      TextFormField(
                        key: const Key('login.login'),
                        controller: _login,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email, AutofillHints.telephoneNumber],
                        decoration: InputDecoration(labelText: context.l10n.emailOrPhone),
                        validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.enterEmailOrPhone : null,
                      ),
                      const FieldGap(),
                      TextFormField(
                        key: const Key('login.password'),
                        controller: _password,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: context.l10n.password,
                          suffixIcon: IconButton(
                            tooltip: _obscure ? context.l10n.showPassword : context.l10n.hidePassword,
                            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? context.l10n.enterPassword : null,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          key: const Key('login.forgot'),
                          onPressed: _busy ? null : () => context.push('/forgot-password'),
                          child: Text(context.l10n.forgotPasswordLink),
                        ),
                      ),
                      const FieldGap(large: true),
                      PrimaryButton(
                        key: const Key('login.submit'),
                        label: context.l10n.logIn,
                        busy: _busy,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: Space.x3),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(context.l10n.noAccountPrompt),
                          TextButton(
                            onPressed: _busy ? null : () => context.go('/register'),
                            child: Text(context.l10n.registerLink),
                          ),
                        ],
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
