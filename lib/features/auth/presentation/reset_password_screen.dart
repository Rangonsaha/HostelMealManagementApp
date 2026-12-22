import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/data/auth_repository.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';

const _cooldownSeconds = 60;

/// Forgot password, step 2: the emailed code plus a new password. On success the user is signed in
/// and the router moves on.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _cooldownSeconds;
  bool _busy = false;
  bool _resending = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = _cooldownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  String get _language => Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en';

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .resetPassword(email: widget.email, code: _code.text.trim(), newPassword: _password.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    if (_resending) return;
    final messenger = ScaffoldMessenger.of(context);
    final sent = context.l10n.codeSent;
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).forgotPassword(email: widget.email, language: _language);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(sent)));
      _startCountdown();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _secondsLeft <= 0 && !_resending && !_busy;
    final toggle = IconButton(
      tooltip: _obscure ? context.l10n.showPassword : context.l10n.hidePassword,
      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(Space.x6, Space.x8, Space.x6, Space.x8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ScreenIntro(
                        title: context.l10n.forgotPasswordTitle,
                        message: context.l10n.resetCodeSentTo(widget.email),
                      ),
                      const SizedBox(height: Space.x6),
                      if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
                      TextFormField(
                        key: const Key('reset.code'),
                        controller: _code,
                        keyboardType: TextInputType.number,
                        maxLength: 12, // room for a pasted "123 456"; the server strips separators
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        decoration: InputDecoration(labelText: context.l10n.resetCode, counterText: ''),
                        validator: (v) => (v ?? '').trim().isEmpty ? context.l10n.enterResetCode : null,
                      ),
                      const FieldGap(),
                      TextFormField(
                        key: const Key('reset.password'),
                        controller: _password,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: context.l10n.newPassword,
                          helperText: context.l10n.atLeast8,
                          suffixIcon: toggle,
                        ),
                        validator: (v) {
                          final s = v ?? '';
                          if (s.length < 8) return context.l10n.atLeast8;
                          if (s.length > 128) return context.l10n.vMaxChars(128);
                          return null;
                        },
                      ),
                      const FieldGap(),
                      TextFormField(
                        key: const Key('reset.confirm'),
                        controller: _confirm,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(labelText: context.l10n.confirmNewPassword),
                        validator: (v) => v != _password.text ? context.l10n.passwordsDontMatch : null,
                      ),
                      const FieldGap(large: true),
                      PrimaryButton(
                        key: const Key('reset.submit'),
                        label: context.l10n.resetPasswordButton,
                        busy: _busy,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        key: const Key('reset.resend'),
                        onPressed: canResend ? _resend : null,
                        child: Text(_secondsLeft <= 0 ? context.l10n.resendCode : context.l10n.resendCodeIn(_secondsLeft)),
                      ),
                      TextButton(
                        key: const Key('reset.back'),
                        onPressed: _busy ? null : () => context.go('/login'),
                        child: Text(context.l10n.backToLogin),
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
