/// App configuration. Nothing secret lives here.
///
/// Pass the API address at build time:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5076
class AppConfig {
  const AppConfig._();

  static const String _fromDefine = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the HostelMealManagement API, without a trailing slash.
  static String get apiBaseUrl {
    if (_fromDefine.isNotEmpty) return _stripSlash(_fromDefine);
    return 'https://hostelmeal-api.onrender.com';
  }

  static String _stripSlash(String url) => url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
