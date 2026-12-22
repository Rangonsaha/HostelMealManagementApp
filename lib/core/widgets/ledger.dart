import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/widgets/async_views.dart' show errorMessage;
import 'package:hostel_meal/core/l10n.dart';

/// Building blocks for the "ledger" layout: a page is a few headed sections of
/// hairline-divided rows. Only the most important block on a screen sits on a [Panel].

/// A section heading with an optional action on the right (e.g. "See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.top = Space.x6});

  final String title;
  final Widget? action;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: Space.x1),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppType.heading.copyWith(color: context.palette.textPrimary)),
              ),
            ),
            // Optically align the action's text (not its padded tap area) with the right edge.
            if (action != null) Transform.translate(offset: const Offset(Space.x3, 0), child: action),
          ],
        ),
      ),
    );
  }
}

/// The single raised surface of a screen. Flat: a hairline border, no shadow.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Space.x4)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: p.divider),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Rows separated by hairlines, with a hairline above and below the group.
class LedgerGroup extends StatelessWidget {
  const LedgerGroup({super.key, required this.children, this.edges = true});

  final List<Widget> children;

  /// Draw the top and bottom rules.
  final bool edges;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[if (edges) const Divider()];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider());
      rows.add(children[i]);
    }
    if (edges) rows.add(const Divider());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

/// `Label            ৳1,250.00`
/// `supporting text`
///
/// The value is right-aligned in tabular figures; the label wraps rather than
/// pushing the value off screen.
class LedgerRow extends StatelessWidget {
  const LedgerRow({
    super.key,
    required this.label,
    this.caption,
    required this.value,
    this.emphasis = false,
    this.padding = const EdgeInsets.symmetric(vertical: Space.x3),
  });

  final String label;
  final String? caption;

  /// Usually an [Amount] or a [LedgerValue].
  final Widget value;

  /// Totals: label and value in the strong weight.
  final bool emphasis;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: padding,
      // The value takes the width it needs (up to 60%), the label gets the rest.
      child: LayoutBuilder(
        builder: (context, box) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: (emphasis ? AppType.bodyStrong : AppType.body).copyWith(color: p.textPrimary)),
                  if (caption != null) ...[
                    const SizedBox(height: 2),
                    Text(caption!, style: AppType.secondary.copyWith(color: p.textSecondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Space.x4),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
              child: value,
            ),
          ],
        ),
      ),
    );
  }
}

/// A non-money value for a [LedgerRow] (meal counts, "—").
class LedgerValue extends StatelessWidget {
  const LedgerValue(this.text, {super.key, this.color, this.strong = true});

  final String text;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.end,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.fade,
    style: (strong ? AppType.bodyStrong : AppType.body).tabular.copyWith(color: color ?? context.palette.textPrimary),
  );
}

/// A flat placeholder block shown while data loads. No shimmer: it simply holds the space
/// the content will take, so nothing jumps when it arrives.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.width, this.height = 14, this.radius = 6});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: context.palette.surfaceMuted, borderRadius: BorderRadius.circular(radius)),
    ),
  );
}

/// Skeleton rows matching [LedgerRow]'s rhythm.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: LedgerGroup(
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.x4),
              child: Row(
                children: [
                  Skeleton(width: i.isEven ? 120 : 90),
                  const Spacer(),
                  const Skeleton(width: 72),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A compact, in-place error for one section, so one failed request doesn't blank the screen.
class InlineError extends StatelessWidget {
  const InlineError({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final offline = error is ApiException && (error as ApiException).kind == ApiErrorKind.network;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.x2),
      child: Row(
        children: [
          Icon(offline ? Icons.cloud_off_outlined : Icons.error_outline_rounded, size: 20, color: p.error),
          const SizedBox(width: Space.x3),
          Expanded(
            child: Text(errorMessage(error), style: AppType.secondary.copyWith(color: p.textPrimary)),
          ),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}

/// A quiet one-line note for a section with nothing in it.
class InlineEmpty extends StatelessWidget {
  const InlineEmpty(this.message, {super.key, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: AppType.body.copyWith(color: context.palette.textSecondary)),
          if (action != null) ...[const SizedBox(height: Space.x2), action!],
        ],
      ),
    );
  }
}

/// One step of a worked calculation:
///
/// `   Your meals            60.5`
/// ` × Meal rate          ৳150.01`
/// ` = Food cost        ৳9,075.60`
///
/// Result lines (`=`) get a rule above them, like a sum written on paper, so each
/// figure can be checked against the lines before it.
class CalcLine extends StatelessWidget {
  const CalcLine({
    super.key,
    this.op = '',
    required this.label,
    required this.value,
    this.caption,
    this.strong = false,
    this.color,
  });

  /// `×`, `÷`, `+`, `−`, `=` or empty.
  final String op;
  final String label;
  final String? caption;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isResult = op == '=';
    final text = (strong ? AppType.bodyStrong : AppType.body).copyWith(color: color ?? p.textPrimary);
    final line = Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.x2),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 20,
              child: Text(op, style: AppType.body.tabular.copyWith(color: p.textSecondary)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text),
                  if (caption != null) Text(caption!, style: AppType.secondary.copyWith(color: p.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: Space.x3),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.55),
              child: Text(value, textAlign: TextAlign.end, style: text.tabular),
            ),
          ],
        ),
      ),
    );
    if (!isResult) return line;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(padding: EdgeInsets.only(left: 20), child: Divider()),
        line,
      ],
    );
  }
}
