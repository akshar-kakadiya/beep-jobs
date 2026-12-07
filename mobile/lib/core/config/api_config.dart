import 'package:flutter/foundation.dart';

/// Configuration for connecting to the Beep Job Feed backend API.
class ApiConfig {
  ApiConfig._();

  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8000';
  static const String localhostBaseUrl = 'http://127.0.0.1:8000';
  static const String lanExampleBaseUrl = 'http://192.168.1.100:8000';

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Returns the default base URL for the current runtime platform and build mode.
  static String get defaultBaseUrl => resolveDefaultBaseUrl(
        isWeb: kIsWeb,
        isRelease: kReleaseMode,
        envBaseUrl: _envBaseUrl,
        webBaseUri: kIsWeb ? Uri.base : null,
        platform: defaultTargetPlatform,
      );

  /// Pure resolver for computing the default API base URL.
  ///
  /// Priority:
  /// 1. `--dart-define=API_BASE_URL=...` (when valid)
  /// 2. On Flutter Web, `?api=...` query parameter (when valid)
  /// 3. In production Flutter Web builds (`isWeb && isRelease`), returns `''`
  ///    so the app never silently targets `localhost`.
  /// 4. In debug/profile Flutter Web builds, defaults to `http://127.0.0.1:8000`.
  /// 5. On Android, defaults to `http://10.0.2.2:8000`.
  /// 6. On iOS/desktop, defaults to `http://127.0.0.1:8000`.
  static String resolveDefaultBaseUrl({
    required bool isWeb,
    required bool isRelease,
    String envBaseUrl = '',
    Uri? webBaseUri,
    TargetPlatform? platform,
  }) {
    final trimmedEnv = envBaseUrl.trim();
    if (trimmedEnv.isNotEmpty && isValidBaseUrl(trimmedEnv)) {
      return normalizeBaseUrl(trimmedEnv);
    }

    if (isWeb) {
      final webParam = webBaseUri?.queryParameters['api']?.trim() ?? '';
      if (webParam.isNotEmpty && isValidBaseUrl(webParam)) {
        return normalizeBaseUrl(webParam);
      }
      if (isRelease) {
        return '';
      }
      return localhostBaseUrl;
    }

    if (platform == TargetPlatform.android) {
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
