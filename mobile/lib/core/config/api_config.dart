import 'package:flutter/foundation.dart';

/// Configuration for connecting to the Beep Job Feed backend API.
class ApiConfig {
  ApiConfig._();

  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8000';
  static const String localhostBaseUrl = 'http://127.0.0.1:8000';
  static const String lanExampleBaseUrl = 'http://192.168.1.100:8000';

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Returns the default base URL for the current runtime platform.
  ///
  /// Priority:
  /// 1. `--dart-define=API_BASE_URL=...`
  /// 2. On Flutter Web, `?api=...` query parameter if valid
  /// 3. `http://10.0.2.2:8000` on Android (emulator host loopback)
  /// 4. `http://127.0.0.1:8000` on Flutter Web, iOS, and desktop
  static String get defaultBaseUrl {
    final trimmed = _envBaseUrl.trim();
    if (trimmed.isNotEmpty && isValidBaseUrl(trimmed)) {
      return normalizeBaseUrl(trimmed);
    }
    if (kIsWeb) {
      final webParam = Uri.base.queryParameters['api']?.trim() ?? '';
      if (webParam.isNotEmpty && isValidBaseUrl(webParam)) {
        return normalizeBaseUrl(webParam);
      }
      return localhostBaseUrl;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return androidEmulatorBaseUrl;
    }
    return localhostBaseUrl;
  }

  /// Normalizes a user-provided API base URL by trimming whitespace,
  /// removing trailing slashes, and stripping a trailing `/jobs` path if pasted.
  static String normalizeBaseUrl(String raw) {
    var value = raw.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    if (value.toLowerCase().endsWith('/jobs')) {
      value = value.substring(0, value.length - '/jobs'.length);
    }
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  /// Validates that [raw] is a valid HTTP/HTTPS URL with a non-empty host.
  static bool isValidBaseUrl(String raw) {
    final normalized = normalizeBaseUrl(raw);
    final uri = Uri.tryParse(normalized);
    if (uri == null) return false;
    final hasValidScheme = uri.scheme == 'http' || uri.scheme == 'https';
    return hasValidScheme && uri.host.isNotEmpty;
  }
}
