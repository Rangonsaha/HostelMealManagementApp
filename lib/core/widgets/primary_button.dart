import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Full-width button with a busy state, for forms.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.busy = false, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final child = busy
        ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: p.textSecondary))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: Space.x2)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1)),
            ],
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52, minWidth: double.infinity),
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        child: Semantics(label: busy ? context.l10n.working : null, child: child),
      ),
    );
  }
}

/// Full-width secondary action for forms (e.g. "Book and add another").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 52, minWidth: double.infinity),
    child: OutlinedButton(
      onPressed: onPressed,
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}

/// A destructive text action placed at the end of an edit form ("Delete expense").
class DestructiveTextButton extends StatelessWidget {
  const DestructiveTextButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: kTouchTarget, minWidth: double.infinity),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: context.palette.error),
      child: Text(label),
    ),
  );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, required this.icon, required this.fg, required this.bg});

  final String message;
  final IconData icon;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: Space.x3, vertical: Space.x3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.sm)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: Space.x3),
            Expanded(
              child: Text(message, style: AppType.secondary.copyWith(color: context.palette.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A form-level error box (for errors not tied to one field).
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _Banner(message: message, icon: Icons.error_outline_rounded, fg: p.error, bg: p.errorSoft);
  }
}

/// An info box, e.g. "Your session expired".
class InfoBanner extends StatelessWidget {
  const InfoBanner(this.message, {super.key, this.icon = Icons.info_outline_rounded});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _Banner(message: message, icon: icon, fg: p.primary, bg: p.primarySoft);
  }
}

/// A caution box for data the user should double-check (e.g. billing warnings).
class WarningBanner extends StatelessWidget {
  const WarningBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _Banner(message: message, icon: Icons.warning_amber_rounded, fg: p.pending, bg: p.pendingSoft);
  }
}
