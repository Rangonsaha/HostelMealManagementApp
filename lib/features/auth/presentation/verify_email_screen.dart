import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';

const _defaultCooldown = 60;

/// Upper bound for a server-sent wait: the per-day send cap can ask for up to 24 hours.
const _maxWaitSeconds = 24 * 60 * 60;

/// `m:ss`, or `h:mm:ss` once the wait is an hour or more.
String formatWait(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _defaultCooldown;
  bool _busy = false;
  bool _resending = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown(_defaultCooldown);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _timer?.cancel();
    _secondsLeft = seconds.clamp(1, _maxWaitSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  String get _language => Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en';

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (code.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).verifyEmail(code);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    if (_resending) return;
    final messenger = ScaffoldMessenger.of(context);
    final sent = context.l10n.codeSent;
    final controller = ref.read(authControllerProvider.notifier);
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await controller.resendVerification(language: _language);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(sent)));
      _startCountdown(_defaultCooldown);
    } on ApiException catch (e) {
      if (e.code == 'email_already_verified') {
        await controller.restore(); // already verified: refresh the profile so the router moves on
        return;
      }
      if (!mounted) return;
      setState(() => _error = e);
      if (e.statusCode == 429) _startCountdown(e.retryAfterSeconds ?? _defaultCooldown);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final email = auth is AuthSignedIn ? (auth.user.email ?? '') : '';
    final canResend = _secondsLeft <= 0 && !_resending && !_busy;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(Space.x6, Space.x8, Space.x6, Space.x8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScreenIntro(title: context.l10n.verifyEmailTitle, message: context.l10n.verifyEmailMessage(email)),
                  const SizedBox(height: Space.x6),
                  if (_error != null) ...[FormErrorBanner(_error!.userMessage), const FieldGap()],
                  TextField(
                    key: const Key('verify.code'),
                    controller: _code,
                    keyboardType: TextInputType.number,
                    maxLength: 12, // room for a pasted "123 456"; the server strips separators
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _verify(),
                    decoration: InputDecoration(labelText: context.l10n.verificationCode, counterText: ''),
                  ),
                  const FieldGap(large: true),
                  PrimaryButton(
                    key: const Key('verify.submit'),
                    label: context.l10n.verify,
                    busy: _busy,
                    onPressed: _verify,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    key: const Key('verify.resend'),
                    onPressed: canResend ? _resend : null,
                    child: Text(
                      _secondsLeft <= 0
                          ? context.l10n.resendCode
                          : _secondsLeft <= _defaultCooldown
                          ? context.l10n.resendCodeIn(_secondsLeft)
                          : context.l10n.resendCodeAfter(formatWait(_secondsLeft)),
                    ),
                  ),
                  TextButton(
                    key: const Key('verify.signout'),
                    onPressed: _busy ? null : () => ref.read(authControllerProvider.notifier).logout(),
                    child: Text(context.l10n.wrongEmailSignOut),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
