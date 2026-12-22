import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:material_ui/material_ui.dart';

/// A money amount in tabular figures, right-aligned by default.
class Amount extends StatelessWidget {
  const Amount(this.value, {super.key, this.style, this.color, this.signed = false, this.textAlign = TextAlign.end});

  final double value;
  final TextStyle? style;
  final Color? color;

  /// Show `+` / `−` in front of the amount.
  final bool signed;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final base = style ?? AppType.bodyStrong;
    return Text(
      signed ? formatSignedMoney(value) : formatMoney(value),
      textAlign: textAlign,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.fade,
      style: base.tabular.copyWith(color: color ?? base.color ?? context.palette.textPrimary),
    );
  }
}

/// The large statement figure: `৳4,875.60` with the currency sign and paisa set smaller,
/// so the taka amount reads first. Scales down rather than wrapping on narrow screens.
class HeroAmount extends StatelessWidget {
  const HeroAmount(this.value, {super.key, this.color});

  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final parts = moneyParts(value);
    final big = AppType.display.tabular.copyWith(color: color ?? p.textPrimary);
    final small = big.copyWith(fontSize: 22, letterSpacing: -0.2, fontWeight: FontWeight.w600);
    return Semantics(
      label: formatMoney(value),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${parts.symbol} ',
                style: small.copyWith(color: p.textSecondary),
              ),
              TextSpan(text: parts.whole, style: big),
              TextSpan(text: parts.fraction, style: small),
            ],
          ),
          maxLines: 1,
        ),
      ),
    );
  }
}
