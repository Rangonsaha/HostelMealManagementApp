import 'package:flutter/foundation.dart';

/// Pass the API address at build time using --dart-define=API_BASE_URL=...
class AppConfig {
  const AppConfig._();

  static const String _fromDefine = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the HostelMealManagement API, without a trailing slash.
  static String get apiBaseUrl {
    if (_fromDefine.isNotEmpty) return _stripSlash(_fromDefine);
    if (kReleaseMode) {
      throw StateError('API_BASE_URL must be provided for release builds.');
    }
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:5076'
        : 'http://localhost:5076';
  }

  static String _stripSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
