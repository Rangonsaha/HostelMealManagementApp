import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Shows loading / error (with Retry) / data for an [AsyncValue].
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({super.key, required this.value, required this.data, required this.onRetry, this.loading});

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;

  /// Optional placeholder shaped like the content (defaults to a small spinner).
  final WidgetBuilder? loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      data: data,
      loading: () => loading?.call(context) ?? const LoadingView(),
      error: (error, _) => ErrorView(error: error, onRetry: onRetry),
    );
  }
}

/// A quiet centred spinner for whole-screen loads.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 2.5)));
}

/// Whole-screen error: what happened, what to do, and a Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isNetwork = error is ApiException && (error as ApiException).kind == ApiErrorKind.network;
    return _CenteredMessage(
      icon: isNetwork ? Icons.cloud_off_outlined : Icons.error_outline_rounded,
      iconColor: p.error,
      title: isNetwork ? context.l10n.noConnection : context.l10n.couldNotLoad,
      message: errorMessage(error),
      action: onRetry == null
          ? null
          : OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(context.l10n.retry),
            ),
    );
  }
}

/// Whole-screen empty state: says what is missing and, where possible, how to add it.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => _CenteredMessage(
    icon: icon,
    iconColor: context.palette.textTertiary,
    title: title,
    message: message,
    action: action,
  );
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.icon, required this.iconColor, required this.title, this.message, this.action});

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.x8, vertical: Space.x6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: iconColor),
              const SizedBox(height: Space.x3),
              Text(
                title,
                style: AppType.heading.copyWith(color: p.textPrimary),
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: Space.x1),
                Text(
                  message!,
                  style: AppType.secondary.copyWith(color: p.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[const SizedBox(height: Space.x5), action!],
            ],
          ),
        ),
      ),
    );
  }
}

/// A scrollable wrapper so empty and error states still work with pull-to-refresh.
class ScrollableFill extends StatelessWidget {
  const ScrollableFill({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: child,
      ),
    ),
  );
}

/// User-facing text for any error.
String errorMessage(Object error) => error is ApiException ? error.userMessage : currentL10n().genericError;

void showSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final p = context.palette;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              size: 20,
              color: error ? p.onPrimary : p.primarySoft,
            ),
            const SizedBox(width: Space.x3),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: error ? p.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final p = context.palette;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actionsPadding: const EdgeInsets.fromLTRB(Space.x4, 0, Space.x4, Space.x4),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(foregroundColor: p.textSecondary),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: destructive ? FilledButton.styleFrom(backgroundColor: p.error, foregroundColor: p.onPrimary) : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel ?? context.l10n.confirm),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// A status or role label: a small dot and coloured text. No filled pill, so it stays
/// readable without competing with amounts.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.palette.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.caption.copyWith(color: c, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
