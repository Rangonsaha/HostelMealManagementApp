import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';

/// Shown while the saved session is checked, or when the server can't be reached to check it.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(Space.x6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandMark(size: 44),
                  const SizedBox(height: Space.x8),
                  if (auth is AuthOffline) ...[
                    Icon(Icons.cloud_off_outlined, color: p.error, size: 28),
                    const SizedBox(height: Space.x3),
                    Text(context.l10n.cantReachServer, style: AppType.heading.copyWith(color: p.textPrimary)),
                    const SizedBox(height: Space.x1),
                    Text(
                      auth.message,
                      textAlign: TextAlign.center,
                      style: AppType.secondary.copyWith(color: p.textSecondary),
                    ),
                    const SizedBox(height: Space.x5),
                    FilledButton.icon(
                      onPressed: () => ref.read(authControllerProvider.notifier).restore(),
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      label: Text(context.l10n.retry),
                    ),
                    const SizedBox(height: Space.x2),
                    TextButton(
                      onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                      style: TextButton.styleFrom(foregroundColor: p.textSecondary),
                      child: Text(context.l10n.logOut),
                    ),
                  ] else
                    const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
