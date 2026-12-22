import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/widgets/amount.dart';

/// One money movement: direction icon, title, supporting line, right-aligned amount.
/// Money in (payments) is signed and green; money out (expenses) is plain.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.incoming,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final double amount;
  final bool incoming;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                incoming ? Icons.south_west_rounded : Icons.north_east_rounded,
                size: 18,
                color: p.textSecondary,
                semanticLabel: incoming ? context.l10n.moneyIn : context.l10n.moneyOut,
              ),
            ),
            const SizedBox(width: Space.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.secondary.copyWith(color: p.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Space.x3),
            Amount(amount, signed: incoming, color: incoming ? p.success : p.textPrimary),
          ],
        ),
      ),
    );
  }
}

/// A small caption that starts a group of rows, e.g. `Today` or `Wed, 10 Dec`.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key, this.first = false, this.trailing});

  final String text;
  final bool first;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final style = AppType.caption.copyWith(color: context.palette.textSecondary);
    return Padding(
      padding: EdgeInsets.only(top: first ? Space.x2 : Space.x5, bottom: Space.x2),
      child: Row(
        children: [
          Expanded(child: Text(text, style: style)),
          if (trailing != null) Text(trailing!, style: style.tabular),
        ],
      ),
    );
  }
}

/// Initials on a neutral disc. Every member gets the same quiet treatment.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar(this.name, {super.key, this.size = 36});

  final String name;
  final double size;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: p.surfaceMuted, shape: BoxShape.circle),
        child: Text(
          _initials,
          style: AppType.caption.copyWith(color: p.textSecondary, fontSize: size * 0.36, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// A navigation row: outline icon, title, optional subtitle, chevron.
class NavRow extends StatelessWidget {
  const NavRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.destructive = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool destructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = destructive ? p.error : p.textPrimary;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.x3),
          child: Row(
            children: [
              Icon(icon, size: 22, color: destructive ? p.error : p.textSecondary),
              const SizedBox(width: Space.x4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppType.body.copyWith(color: fg, fontWeight: FontWeight.w500),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppType.secondary.copyWith(color: p.textSecondary)),
                    ],
                  ],
                ),
              ),
              if (showChevron && !destructive) Icon(Icons.chevron_right_rounded, color: p.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
