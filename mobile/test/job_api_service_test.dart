import 'dart:convert';

import 'package:beep_job_feed/services/job_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('JobApiService', () {
    test('buildJobsUri includes expected query parameters', () {
      final service = JobApiService(
        client: MockClient((_) async => http.Response('[]', 200)),
        baseUrl: 'http://127.0.0.1:8000/',
      );

      final defaultUri = service.buildJobsUri();
      expect(defaultUri.toString(),
          'http://127.0.0.1:8000/jobs?fresher_only=true');

      final filteredUri = service.buildJobsUri(
        city: 'Pune',
        query: 'analyst',
        fresherOnly: false,
      );
      expect(filteredUri.path, '/jobs');
      expect(filteredUri.queryParameters, {
        'fresher_only': 'false',
        'city': 'Pune',
        'q': 'analyst',
      });
    });

    test('fetchJobs parses JSON array response', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/jobs');
        expect(request.url.queryParameters['city'], 'Pune');
        return http.Response(
          jsonEncode([
            {
              'id': 'J006',
              'title': 'Data Analyst',
              'company': 'Acme Labs',
              'city': 'Pune',
              'experience': '0-2 yrs',
              'posted_on': '2026-11-16',
              'url': 'https://jobs.example.com/6',
            }
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = JobApiService(
        client: mockClient,
        baseUrl: 'http://127.0.0.1:8000',
      );

      final jobs = await service.fetchJobs(city: 'Pune');
      expect(jobs, hasLength(1));
      expect(jobs.first.id, 'J006');
      expect(jobs.first.title, 'Data Analyst');
    });

    test('fetchJobs throws JobApiException on HTTP error', () async {
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({'error': 'Database unavailable'}),
          500,
        );
      });

      final service = JobApiService(
        client: mockClient,
        baseUrl: 'http://127.0.0.1:8000',
      );

      expect(
        () => service.fetchJobs(),
        throwsA(
          isA<JobApiException>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having((e) => e.message, 'message', 'Database unavailable'),
        ),
      );
    });

    test('fetchJobs throws JobApiException when baseUrl is empty', () async {
      final service = JobApiService(
        client: MockClient((_) async => http.Response('[]', 200)),
        baseUrl: '',
      );

      expect(
        () => service.fetchJobs(),
        throwsA(
          isA<JobApiException>().having(
            (e) => e.message,
            'message',
            contains('API_BASE_URL'),
          ),
        ),
      );
    });
  });
}
