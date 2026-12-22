import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/date_field.dart';
import 'package:hostel_meal/core/widgets/forms.dart';
import 'package:hostel_meal/core/widgets/ledger.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/common/refresh.dart';
import 'package:hostel_meal/features/meals/data/meals_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';
import 'package:material_ui/material_ui.dart';

/// Admin: book fixed meals for one day (within ±7 days of today). Never automatic.
class FixedMealsScreen extends ConsumerStatefulWidget {
  const FixedMealsScreen({super.key, required this.hostelId});

  final int hostelId;

  @override
  ConsumerState<FixedMealsScreen> createState() => _FixedMealsScreenState();
}

class _FixedMealsScreenState extends ConsumerState<FixedMealsScreen> {
  late DateTime _date = DhakaClock().today();
  bool _busy = false;
  String? _error;
  FixedMealsResult? _result;

  Future<void> _generate() async {
    final ok = await confirmDialog(
      context,
      title: context.l10n.generateFixedMealsQ,
      message: context.l10n.generateFixedMealsMessage(formatDate(_date)),
      confirmLabel: context.l10n.generate,
    );
    if (!ok) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await ref.read(mealsRepositoryProvider).generateFixedMeals(widget.hostelId, _date);
      refreshAfterWrite(ref);
      if (mounted) setState(() => _result = r);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.kind == ApiErrorKind.conflict ? context.l10n.fixedMealsOff : e.userMessage);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final today = DhakaClock().today();
    final r = _result;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.fixedMeals)),
      body: FormBody(
        children: [
          Text(context.l10n.fixedMealsIntro, style: AppType.body.copyWith(color: p.textSecondary)),
          const FieldGap(large: true),
          if (_error != null) ...[FormErrorBanner(_error!), const FieldGap()],
          DayStrip(
            label: context.l10n.day,
            value: _date,
            anchor: today,
            before: 1,
            firstDate: today.subtract(const Duration(days: 7)),
            lastDate: today.add(const Duration(days: 7)),
            onChanged: (d) => setState(() {
              _date = d;
              _result = null;
            }),
          ),
          const FieldGap(large: true),
          PrimaryButton(label: context.l10n.generateFixedMeals, busy: _busy, onPressed: _generate),
          if (r != null) ...[
            SectionHeader(context.l10n.fixedRowsFor(r.fixedMealRows, formatDate(r.mealDate))),
            for (final n in r.notes) ...[InfoBanner(n), const SizedBox(height: Space.x2)],
            if (r.meals.isEmpty)
              InlineEmpty(context.l10n.noMealsBookedDay)
            else
              LedgerGroup(
                children: [
                  for (final m in r.meals)
                    LedgerRow(
                      label: m.userName,
                      caption: context.l10n.fixedRowCaption(
                        m.mealType,
                        formatQuantity(m.fixedQuantity),
                        formatQuantity(m.manualQuantity),
                      ),
                      value: LedgerValue(formatQuantity(m.quantity)),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
