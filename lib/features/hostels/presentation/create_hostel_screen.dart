import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/hostels_repository.dart';
import '../../../core/l10n.dart';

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

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final hostel = await ref
          .read(hostelsRepositoryProvider)
          .create(name: _name.text, address: _address.text, phone: _phone.text);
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
            const FieldGap(large: true),
            PrimaryButton(label: context.l10n.createHostel, busy: _busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
