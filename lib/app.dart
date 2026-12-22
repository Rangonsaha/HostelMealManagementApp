import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/language.dart';
import 'package:hostel_meal/core/theme.dart';
import 'package:hostel_meal/router.dart';

class HostelMealApp extends ConsumerWidget {
  const HostelMealApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(languageProvider).locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      builder: (context, child) => _LocaleSync(child: child!),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

/// Keeps number and date formatting (which reads [Intl.defaultLocale]) in step with the
/// language on screen. When the language changes, every widget is rebuilt so no figure is
/// left in the old language's digits.
class _LocaleSync extends StatelessWidget {
  const _LocaleSync({required this.child});

  final Widget child;
  static String? _applied;

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    Intl.defaultLocale = code;
    if (_applied != null && _applied != code) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        void rebuild(Element e) {
          e.markNeedsBuild();
          e.visitChildren(rebuild);
        }

        WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
      });
    }
    _applied = code;
    return child;
  }
}
