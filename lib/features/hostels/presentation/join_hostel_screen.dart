import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Normalises what the user typed: case, dashes and spaces are ignored by the API.
String normalizeJoinCode(String input) => input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

class JoinHostelScreen extends ConsumerStatefulWidget {
  const JoinHostelScreen({super.key});

  @override
  ConsumerState<JoinHostelScreen> createState() => _JoinHostelScreenState();
}

class _JoinHostelScreenState extends ConsumerState<JoinHostelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final result = await ref.read(hostelsRepositoryProvider).join(_code.text);
      ref.invalidate(myHostelsProvider);
      if (!mounted) return;
      showSnack(context, context.l10n.youJoined(result.hostelName));
      context.go('/h/${result.hostelId}/home');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = switch (e.kind) {
          ApiErrorKind.validation => context.l10n.joinInvalidCode,
          ApiErrorKind.conflict => context.l10n.joinAlreadyMember,
          ApiErrorKind.forbidden => context.l10n.joinDeactivated,
          ApiErrorKind.unavailable => context.l10n.joinUnavailable,
          _ => e.userMessage,
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: FormBody(
          children: [
            ScreenIntro(title: context.l10n.joinAHostel, message: context.l10n.joinIntro),
            const SizedBox(height: Space.x6),
            if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
            TextFormField(
              key: const Key('join.code'),
              controller: _code,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              textAlign: TextAlign.center,
              style: AppType.title.tabular.copyWith(letterSpacing: 3, color: p.textPrimary),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\- ]')),
                LengthLimitingTextInputFormatter(20),
              ],
              decoration: InputDecoration(labelText: context.l10n.joiningCode, hintText: 'XXXX-XXXX-XXXX'),
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => normalizeJoinCode(v ?? '').length < 6 ? context.l10n.enterFullCode : null,
            ),
            const FieldGap(large: true),
            PrimaryButton(label: context.l10n.joinHostel, busy: _busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
