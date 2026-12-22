import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/data/auth_repository.dart';
import 'package:material_ui/material_ui.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Forgot password, step 1: ask for the account email and send a reset code.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String get _language => Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en';

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).forgotPassword(email: email, language: _language);
      // Replace this screen but keep login underneath, so Back returns to login instead of closing the app.
      if (mounted) context.pushReplacement(Uri(path: '/reset-password', queryParameters: {'email': email}).toString());
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(Space.x6, Space.x4, Space.x6, Space.x8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ScreenIntro(title: context.l10n.forgotPasswordTitle, message: context.l10n.forgotPasswordIntro),
                    const SizedBox(height: Space.x6),
                    if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
                    TextFormField(
                      key: const Key('forgot.email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.email],
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(labelText: context.l10n.email),
                      validator: (v) {
                        final s = v?.trim() ?? '';
                        if (s.isEmpty) return context.l10n.enterYourEmail;
                        if (!_emailPattern.hasMatch(s)) return context.l10n.enterValidEmail;
                        return null;
                      },
                    ),
                    const FieldGap(large: true),
                    PrimaryButton(
                      key: const Key('forgot.submit'),
                      label: context.l10n.sendCode,
                      busy: _busy,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
