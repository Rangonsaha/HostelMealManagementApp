import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The language the user picked. [system] follows the phone's language.
enum AppLanguage {
  system,
  en,
  bn;

  /// The locale to force, or null to let the phone's language decide.
  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.en => const Locale('en'),
    AppLanguage.bn => const Locale('bn'),
  };

  static AppLanguage parse(String? s) =>
      AppLanguage.values.firstWhere((v) => v.name == s, orElse: () => AppLanguage.system);
}

/// Remembers the chosen language on the device.
class LanguageStorage {
  LanguageStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'hmm.language';
  final FlutterSecureStorage _storage;

  Future<AppLanguage> read() async {
    try {
      return AppLanguage.parse(await _storage.read(key: _key));
    } catch (_) {
      return AppLanguage.system;
    }
  }

  Future<void> save(AppLanguage language) async {
    try {
      await _storage.write(key: _key, value: language.name);
    } catch (_) {
      // Not saved: the choice still applies until the app is closed.
    }
  }
}

final languageStorageProvider = Provider<LanguageStorage>((ref) => LanguageStorage());

/// The language read from storage at startup; main() overrides it.
final initialLanguageProvider = Provider<AppLanguage>((ref) => AppLanguage.system);

class LanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => ref.read(initialLanguageProvider);

  Future<void> set(AppLanguage language) async {
    if (language == state) return;
    state = language;
    await ref.read(languageStorageProvider).save(language);
  }
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(LanguageController.new);
