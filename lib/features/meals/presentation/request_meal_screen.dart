import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/validators.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/date_field.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/common/refresh.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Request a meal. Members request for themselves, today or later. Admins may pick a member and any date,
/// and can keep the form open to book several entries in a row.
class RequestMealScreen extends ConsumerStatefulWidget {
  const RequestMealScreen({super.key, required this.hostelId});

  final int hostelId;

  @override
  ConsumerState<RequestMealScreen> createState() => _RequestMealScreenState();
}

class _RequestMealScreenState extends ConsumerState<RequestMealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController(text: '1');
  int? _mealTypeId;
  int? _forUserId; // admins only; null = myself
  late DateTime _date = DhakaClock().today();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _submit({bool another = false}) async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final me = ref.read(currentUserIdProvider);
      final created = await ref
          .read(mealsRepositoryProvider)
          .create(
            widget.hostelId,
            mealTypeId: _mealTypeId!,
            mealDate: _date,
            quantity: parseDecimal(_quantity.text)!,
            userId: (_forUserId == null || _forUserId == me) ? null : _forUserId,
          );
      refreshAfterWrite(ref);
      if (!mounted) return;
      // An admin's meal is approved at once; a member's waits for an admin.
      showSnack(context, created.isApproved ? context.l10n.mealBooked : context.l10n.mealSentForApproval);
      if (another) {
        // Keep meal type and date; the next entry is usually another member or meal.
        setState(() => _quantity.text = '1');
      } else {
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.kind == ApiErrorKind.conflict ? context.l10n.alreadyBooked : e.userMessage);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isHostelAdminProvider(widget.hostelId));
    final mealTypes = ref.watch(hostelMealTypesProvider(widget.hostelId));
    final members = isAdmin ? ref.watch(activeMembersProvider(widget.hostelId)) : null;
    final me = ref.watch(currentUserIdProvider);
    final today = DhakaClock().today();

    return Scaffold(
      appBar: AppBar(title: Text(isAdmin ? context.l10n.requestMeal : context.l10n.askForMeal)),
      body: AsyncValueView(
        value: mealTypes,
        onRetry: () => ref.invalidate(hostelMealTypesProvider(widget.hostelId)),
        data: (types) {
          final active = types.where((t) => t.isActive).toList();
          _mealTypeId ??= active.isEmpty ? null : active.first.id;
          return Form(
            key: _formKey,
            child: FormBody(
              children: [
                if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
                if (isAdmin && members != null) ...[
                  _MemberPicker(
                    members: members,
                    me: me,
                    value: _forUserId ?? me,
                    onChanged: (v) => setState(() => _forUserId = v),
                  ),
                  const FieldGap(large: true),
                ],
                if (active.isEmpty)
                  InfoBanner(context.l10n.noMealTypes)
                else
                  ChoiceField<int>(
                    label: context.l10n.meal,
                    options: [for (final t in active) Choice(t.id, mealName(context, t.name))],
                    value: _mealTypeId,
                    onChanged: (v) => setState(() => _mealTypeId = v),
                    validator: (v) => v == null ? context.l10n.chooseMeal : null,
                  ),
                const FieldGap(large: true),
                DayStrip(
                  label: context.l10n.date,
                  value: _date,
                  anchor: today,
                  before: isAdmin ? 1 : 0,
                  firstDate: isAdmin ? today.subtract(const Duration(days: 365)) : today,
                  lastDate: today.add(const Duration(days: requestHorizonDays)),
                  onChanged: (d) => setState(() => _date = d),
                ),
                const FieldGap(large: true),
                QuantityField(controller: _quantity),
                const SizedBox(height: Space.x8),
                PrimaryButton(
                  label: isAdmin ? context.l10n.sendRequest : context.l10n.submitMealRequest,
                  busy: _busy,
                  onPressed: _mealTypeId == null ? null : () => _submit(),
                ),
                if (isAdmin) ...[
                  const SizedBox(height: Space.x3),
                  SecondaryButton(
                    label: context.l10n.sendAndAddAnother,
                    onPressed: (_busy || _mealTypeId == null) ? null : () => _submit(another: true),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MemberPicker extends StatelessWidget {
  const _MemberPicker({required this.members, required this.me, required this.value, required this.onChanged});

  final AsyncValue<List<HostelMember>> members;
  final int? me;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final list = members.asData?.value ?? const <HostelMember>[];
    return DropdownButtonFormField<int>(
      isExpanded: true,
      initialValue: list.any((m) => m.userId == value) ? value : null,
      decoration: InputDecoration(
        labelText: context.l10n.forMember,
        helperText: members.isLoading ? context.l10n.loadingMembers : null,
      ),
      items: [
        for (final m in list)
          DropdownMenuItem(value: m.userId, child: Text(m.userId == me ? context.l10n.nameMe(m.name) : m.name)),
      ],
      onChanged: onChanged,
    );
  }
}
