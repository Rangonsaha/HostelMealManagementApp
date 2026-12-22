import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/year_month.dart';
import 'package:material_ui/material_ui.dart';

/// `December 2026        [This month]  ‹  ›`
///
/// The next arrow stops at [max] (default: the current month). "This month" appears
/// whenever another month is shown.
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.max,
    this.padding = const EdgeInsets.only(left: Space.page, right: Space.x1),
  });

  final YearMonth value;
  final ValueChanged<YearMonth> onChanged;
  final YearMonth? max;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final current = YearMonth.current();
    final limit = max ?? current;
    final canNext = limit.isAfter(value);
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: context.l10n.showingMonth(value.label),
              excludeSemantics: true,
              child: Text(
                value.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.label.copyWith(color: p.textSecondary, fontSize: 14),
              ),
            ),
          ),
          if (value != current) TextButton(onPressed: () => onChanged(current), child: Text(context.l10n.thisMonth)),
          IconButton(
            tooltip: context.l10n.previousMonth,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => onChanged(value.previous),
          ),
          IconButton(
            tooltip: context.l10n.nextMonth,
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: canNext ? () => onChanged(value.next) : null,
          ),
        ],
      ),
    );
  }
}
