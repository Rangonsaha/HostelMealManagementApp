import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final language = await LanguageStorage().read();
  runApp(
    // Retries are off: a failed request shows an error with a Retry button instead of
    // silently hammering the API (which also has rate limits).
    ProviderScope(
      retry: (_, __) => null,
      overrides: [initialLanguageProvider.overrideWithValue(language)],
      child: const HostelMealApp(),
    ),
  );
}
