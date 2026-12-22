import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/rows.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';
import 'package:hostel_meal/features/meals/domain/meal_models.dart';

/// The meals the hostel serves, plus any meal that was eaten this month, so nothing counted is hidden.
List<LookupItem> dailyMealColumns(List<LookupItem> served, List<DailyMeal> meals) {
  final byId = {for (final t in served) t.id: t};
  for (final m in meals) {
    byId.putIfAbsent(m.mealTypeId, () => LookupItem(id: m.mealTypeId, name: m.mealType, isActive: true));
  }
  return byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
}

const double _cellWidth = 52;

/// Booked meals laid out like the entry screen, a number per meal side by side, as list rows
/// for a lazy [ListView] (a month of a big hostel is over a thousand lines).
///
/// [byMember] (admin): per day its total, then one line per member. Otherwise (a member looking
/// at their own meals): one line per day.
List<Widget> dailyMealsRows({
  required List<DailyMeal> meals,
  required List<LookupItem> columns,
  required bool byMember,
}) {
  final today = DhakaClock().today();
  final days = <DateTime, List<DailyMeal>>{};
  for (final m in meals) {
    days.putIfAbsent(DateTime(m.mealDate.year, m.mealDate.month, m.mealDate.day), () => []).add(m);
  }
  final order = days.keys.toList()..sort((a, b) => b.compareTo(a)); // newest first
  double sum(Iterable<DailyMeal> l) => l.fold<double>(0, (s, m) => s + m.quantity);

  final rows = <Widget>[];
  if (!byMember) rows.add(_HeaderRow(columns: columns));
  for (final day in order) {
    final items = days[day]!;
    if (byMember) {
      rows
        ..add(GroupLabel(formatRelativeDay(day, today), trailing: formatQuantity(sum(items))))
        ..add(_HeaderRow(columns: columns));
      final people = <int, List<DailyMeal>>{};
      for (final m in items) {
        people.putIfAbsent(m.userId, () => []).add(m);
      }
      final ids = people.keys.toList()
        ..sort((a, b) => people[a]!.first.userName.toLowerCase().compareTo(people[b]!.first.userName.toLowerCase()));
      for (final id in ids) {
        rows
          ..add(const Divider())
          ..add(_Line(day: day, userId: id, label: people[id]!.first.userName, meals: people[id]!, columns: columns));
      }
      rows.add(const Divider());
    } else {
      rows
        ..add(const Divider())
        ..add(
          _Line(
            day: day,
            userId: items.first.userId,
            label: formatRelativeDay(day, today),
            meals: items,
            columns: columns,
          ),
        );
    }
  }
  return rows;
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.columns});

  final List<LookupItem> columns;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.x1),
      child: Row(
        children: [
          const Spacer(),
          for (final t in columns)
            SizedBox(
              width: _cellWidth,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  mealName(context, t.name),
                  maxLines: 1,
                  style: AppType.caption.copyWith(color: p.textSecondary, fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.day,
    required this.userId,
    required this.label,
    required this.meals,
    required this.columns,
  });

  final DateTime day;
  final int userId;
  final String label;
  final List<DailyMeal> meals;
  final List<LookupItem> columns;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ymd = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.x3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
            ),
          ),
          for (final t in columns)
            SizedBox(
              key: ValueKey('daily-$ymd-$userId-${t.id}'),
              width: _cellWidth,
              child: _cell(context, meals.where((m) => m.mealTypeId == t.id)),
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, Iterable<DailyMeal> ms) {
    final p = context.palette;
    final qty = ms.fold<double>(0, (s, m) => s + m.quantity);
    final fixed = ms.fold<double>(0, (s, m) => s + m.fixedQuantity);
    if (qty == 0) {
      return Text('–', textAlign: TextAlign.center, style: AppType.body.copyWith(color: p.textSecondary));
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (fixed > 0) ...[
            Tooltip(
              message: context.l10n.slotFixed(formatQuantity(fixed)),
              child: Icon(Icons.push_pin_outlined, size: 12, color: p.primary),
            ),
            const SizedBox(width: 2),
          ],
          Text(formatQuantity(qty), style: AppType.bodyStrong.tabular.copyWith(color: p.textPrimary)),
        ],
      ),
    );
  }
}

