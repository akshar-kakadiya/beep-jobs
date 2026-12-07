import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/job.dart';

/// Structured error raised when communicating with the Job Feed backend API.
class JobApiException implements Exception {
  const JobApiException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'JobApiException($message, statusCode: $statusCode)';
}

/// Client for the Beep Job Feed HTTP API (`GET /jobs`).
class JobApiService {
  JobApiService({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 10),
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _baseUrl = ApiConfig.normalizeBaseUrl(baseUrl ?? ApiConfig.defaultBaseUrl);

  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;
  String _baseUrl;

  String get baseUrl => _baseUrl;

  void updateBaseUrl(String newBaseUrl) {
    _baseUrl = ApiConfig.normalizeBaseUrl(newBaseUrl);
  }

  /// Builds the `GET /jobs` URI with optional `city`, `q`, and `fresher_only`
  /// query parameters.
  Uri buildJobsUri({
    String? city,
    String? query,
    bool fresherOnly = true,
  }) {
    final baseUri = Uri.parse(_baseUrl);
    final queryParams = <String, String>{
      'fresher_only': fresherOnly ? 'true' : 'false',
    };
    final trimmedCity = city?.trim() ?? '';
    if (trimmedCity.isNotEmpty) {
      queryParams['city'] = trimmedCity;
    }
    final trimmedQuery = query?.trim() ?? '';
    if (trimmedQuery.isNotEmpty) {
      queryParams['q'] = trimmedQuery;
    }

    final trimmedPath = baseUri.path.endsWith('/')
        ? baseUri.path.substring(0, baseUri.path.length - 1)
        : baseUri.path;
    final normalizedPath = trimmedPath.toLowerCase().endsWith('/jobs')
        ? trimmedPath
        : '$trimmedPath/jobs';

    return baseUri.replace(
      path: normalizedPath,
      queryParameters: queryParams,
    );
  }

  /// Fetches jobs sorted newest first from `GET /jobs`.
  Future<List<Job>> fetchJobs({
    String? city,
    String? query,
    bool fresherOnly = true,
  }) async {
    if (_baseUrl.isEmpty || !ApiConfig.isValidBaseUrl(_baseUrl)) {
      throw const JobApiException(
        'API base URL is not configured. Build with --dart-define=API_BASE_URL=https://<your-api> or set a Server URL.',
      );
    }

    final uri = buildJobsUri(
      city: city,
      query: query,
      fresherOnly: fresherOnly,
    );

    late final http.Response response;
    try {
      response = await _client.get(uri, headers: const {
        'Accept': 'application/json',
      }).timeout(timeout);
    } on TimeoutException catch (e) {
      throw JobApiException(
        'Request timed out while connecting to $_baseUrl.',
        cause: e,
      );
    } catch (e) {
      final hint = kIsWeb
          ? ' Ensure the backend is running and accessible (note: browser requests to a different port require CORS or a local proxy).'
          : ' Verify `python -m jobfeed.server` is running and reachable from this device.';
      throw JobApiException(
        'Unable to reach the Job Feed API at $_baseUrl.$hint',
        cause: e,
      );
    }

    if (response.statusCode != 200) {
      String detail = 'Server returned HTTP ${response.statusCode}.';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['error'] != null) {
          detail = decoded['error'].toString();
        }
      } catch (_) {
        // Keep generic HTTP error message if body is not JSON.
      }
      throw JobApiException(detail, statusCode: response.statusCode);
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('Expected a JSON array of jobs.');
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Job.fromJson)
          .toList(growable: false);
    } on FormatException catch (e) {
      throw JobApiException(
        'Received an invalid response format from the server.',
        cause: e,
      );
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
