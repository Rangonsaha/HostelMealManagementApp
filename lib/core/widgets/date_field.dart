import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// A tappable date input that opens the date picker.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
  });

  final String label;
  final DateTime value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.sm),
      onTap: () async {
        final picked = await pickDate(context, value: value, firstDate: firstDate, lastDate: lastDate);
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20)),
        child: Text(formatDate(value), style: AppType.body.copyWith(color: context.palette.textPrimary)),
      ),
    );
  }
}

/// Opens the date picker with [value] clamped into range. Returns a date-only value.
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime value,
  required DateTime firstDate,
  required DateTime lastDate,
}) async {
  final initial = value.isAfter(lastDate) ? lastDate : (value.isBefore(firstDate) ? firstDate : value);
  final picked = await showDatePicker(context: context, initialDate: initial, firstDate: firstDate, lastDate: lastDate);
  return picked == null ? null : DateTime(picked.year, picked.month, picked.day);
}

/// A horizontal strip of days for quick date choice: `Today  Tomorrow  Tue 15  …  [calendar]`.
///
/// The strip shows [days] days starting at [anchor] (or ending at it when [backwards]),
/// clipped to [firstDate]–[lastDate]. Any other date in range is reachable through the
/// calendar button; a picked date outside the strip is shown as its own selected chip.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.value,
    required this.anchor,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.days = 7,
    this.backwards = false,
    this.before = 0,
    this.label,
  });

  final DateTime value;

  /// Usually today (Dhaka).
  final DateTime anchor;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final int days;
  final bool backwards;

  /// Extra days shown before [anchor] (e.g. 1 to include yesterday).
  final int before;
  final String? label;

  bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final strip = <DateTime>[for (var i = -before; i < days; i++) anchor.add(Duration(days: backwards ? -i : i))]
        .where((d) => !d.isBefore(firstDate) && !d.isAfter(lastDate))
        .toList();
    final outside = !strip.any((d) => _same(d, value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          Text(label!, style: AppType.label.copyWith(color: p.textSecondary)),
          const SizedBox(height: Space.x2),
        ],
        SizedBox(
          height: 60,
          child: Row(
            children: [
              Expanded(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    if (outside) ...[
                      _DayChip(date: value, anchor: anchor, selected: true, onTap: () {}),
                      const SizedBox(width: Space.x2),
                    ],
                    for (final d in strip) ...[
                      _DayChip(date: d, anchor: anchor, selected: _same(d, value), onTap: () => onChanged(d)),
                      const SizedBox(width: Space.x2),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Space.x1),
              SizedBox(
                width: 52,
                height: 60,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(52, 60)),
                  onPressed: () async {
                    final picked = await pickDate(context, value: value, firstDate: firstDate, lastDate: lastDate);
                    if (picked != null) onChanged(picked);
                  },
                  child: Icon(
                    Icons.calendar_month_outlined,
                    color: p.textPrimary,
                    semanticLabel: context.l10n.otherDate,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.date, required this.anchor, required this.selected, required this.onTap});

  final DateTime date;
  final DateTime anchor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final diff = DateTime(date.year, date.month, date.day).difference(anchor).inDays;
    final top = switch (diff) {
      0 => context.l10n.today,
      1 => context.l10n.tomorrow,
      -1 => context.l10n.yesterday,
      _ => formatWeekday(date),
    };
    final bottom = formatDayMonth(date);
    return Semantics(
      selected: selected,
      button: true,
      label: context.l10n.dayAndDate(top, formatDate(date)),
      excludeSemantics: true,
      child: Material(
        color: selected ? p.primarySoft : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.sm),
          side: BorderSide(color: selected ? p.primary : p.divider, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.x3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    top,
                    maxLines: 1,
                    style: AppType.caption.copyWith(color: selected ? p.primary : p.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bottom,
                    maxLines: 1,
                    style: AppType.bodyStrong.tabular.copyWith(color: p.textPrimary, fontSize: 14),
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
