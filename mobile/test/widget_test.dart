import 'dart:convert';

import 'package:beep_job_feed/main.dart';
import 'package:beep_job_feed/services/job_api_service.dart';
import 'package:beep_job_feed/state/job_feed_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final List<Map<String, dynamic>> _sampleJobs = [
  {
    'id': 'J051',
    'title': 'Associate Product Manager',
    'company': 'Orbit Retail',
    'city': 'Gurugram',
    'experience': 'Internship',
    'posted_on': '2026-11-30',
    'url': 'https://jobs.example.com/51',
  },
  {
    'id': 'J006',
    'title': 'Data Analyst',
    'company': 'Acme Labs',
    'city': 'Pune',
    'experience': '0-2 yrs',
    'posted_on': '2026-11-16',
    'url': 'https://jobs.example.com/6',
  },
  {
    'id': 'J010',
    'title': 'Senior Data Analyst',
    'company': 'Lotus Health',
    'city': 'Remote',
    'experience': '3-5 years',
    'posted_on': '2026-11-19',
    'url': 'https://jobs.example.com/10',
  },
];

MockClient _createMockBackend({bool failFirst = false}) {
  var attempts = 0;
  return MockClient((request) async {
    attempts += 1;
    if (failFirst && attempts == 1) {
      return http.Response('{"error": "Offline"}', 503);
    }

    final city = request.url.queryParameters['city'];
    final q = request.url.queryParameters['q']?.toLowerCase();
    final fresherOnly = request.url.queryParameters['fresher_only'] != 'false';

    final filtered = _sampleJobs.where((job) {
      if (fresherOnly && job['experience'] == '3-5 years') return false;
      if (city != null && job['city'] != city) return false;
      if (q != null && !job['title'].toString().toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();

    return http.Response(jsonEncode(filtered), 200);
  });
}

void main() {
  testWidgets(
      'filters by city & query, opens JobDetailsScreen, bookmarks, and resets empty state',
      (WidgetTester tester) async {
    final controller = JobFeedController(
      apiService: JobApiService(
        client: _createMockBackend(),
        baseUrl: 'http://127.0.0.1:8000',
      ),
      searchDebounceDuration: const Duration(milliseconds: 50),
    );

    await tester.pumpWidget(BeepJobFeedApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Associate Product Manager'), findsOneWidget);
    expect(find.text('Data Analyst'), findsOneWidget);
    expect(find.text('Senior Data Analyst'), findsNothing);
    expect(find.text('2 fresher-friendly roles'), findsOneWidget);

    // Filter by Pune city chip.
    final puneChip = find.byKey(const ValueKey('city_chip_Pune'));
    await tester.ensureVisible(puneChip);
    await tester.tap(puneChip);
    await tester.pumpAndSettle();

    expect(find.text('Data Analyst'), findsOneWidget);
    expect(find.text('Associate Product Manager'), findsNothing);
    expect(find.text('1 fresher-friendly role in Pune'), findsOneWidget);

    // Switch back to All Cities and include experienced roles.
    final allCitiesChip = find.byKey(const ValueKey('city_chip_all'));
    await tester.ensureVisible(allCitiesChip);
    await tester.tap(allCitiesChip);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fresher Only (≤1 yr)'));
    await tester.pumpAndSettle();

    expect(find.text('Senior Data Analyst'), findsOneWidget);
    expect(find.text('3 total roles'), findsOneWidget);

    // Search by role title.
    await tester.enterText(find.byType(TextField), 'analyst');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Data Analyst'), findsOneWidget);
    expect(find.text('Senior Data Analyst'), findsOneWidget);
    expect(find.text('Associate Product Manager'), findsNothing);

    // Open full JobDetailsScreen for Data Analyst and bookmark from there.
    await tester.tap(find.text('Data Analyst'));
    await tester.pumpAndSettle();

    expect(find.text('Job Details'), findsOneWidget);
    expect(find.text('Open Original Posting'), findsOneWidget);
    expect(find.text('https://jobs.example.com/6'), findsOneWidget);
    expect(find.text('J006'), findsOneWidget);

    await tester.tap(find.byTooltip('Save job'));
    await tester.pumpAndSettle();

    // Navigate back and verify bookmark state synced.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);

    // Trigger empty state and verify Reset filters restores feed.
    await tester.enterText(find.byType(TextField), 'nonexistent-role');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('No matching jobs found'), findsOneWidget);
    await tester.ensureVisible(find.text('Reset filters'));
    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();

    expect(find.text('Associate Product Manager'), findsOneWidget);
  });

  testWidgets('updates API base URL via ServerSettingsDialog',
      (WidgetTester tester) async {
    final controller = JobFeedController(
      apiService: JobApiService(
        client: _createMockBackend(),
        baseUrl: 'http://127.0.0.1:8000',
      ),
    );

    await tester.pumpWidget(BeepJobFeedApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('API Server Settings'));
    await tester.pumpAndSettle();

    expect(find.text('API Base URL'), findsOneWidget);
    await tester.tap(find.text('Android Emulator'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save & Reload'));
    await tester.pumpAndSettle();

    expect(controller.baseUrl, 'http://10.0.2.2:8000');
  });

  testWidgets('shows error state and recovers on retry',
      (WidgetTester tester) async {
    final controller = JobFeedController(
      apiService: JobApiService(
        client: _createMockBackend(failFirst: true),
        baseUrl: 'http://127.0.0.1:8000',
      ),
    );

    await tester.pumpWidget(BeepJobFeedApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Could not load jobs'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Associate Product Manager'), findsOneWidget);
  });
}
