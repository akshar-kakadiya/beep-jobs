import 'package:beep_job_feed/core/config/api_config.dart';
import 'package:beep_job_feed/models/job.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Job model', () {
    test('parses JSON and formats fields cleanly', () {
      final job = Job.fromJson({
        'id': 'J051',
        'title': 'Associate Product Manager',
        'company': 'Orbit Retail',
        'city': 'Gurugram',
        'experience': 'Internship',
        'posted_on': '2026-11-30',
        'url': 'https://jobs.example.com/51',
      });

      expect(job.id, 'J051');
      expect(job.title, 'Associate Product Manager');
      expect(job.company, 'Orbit Retail');
      expect(job.city, 'Gurugram');
      expect(job.experienceTier, ExperienceTier.internship);
      expect(job.isFresherFriendly, isTrue);
      expect(job.formattedPostedDate, '30 Nov 2026');
      expect(job.companyInitials, 'OR');
      expect(job.isRemote, isFalse);
    });

    test('classifies experience strings consistently with backend rules', () {
      Job makeJob(String exp, {String city = 'Pune'}) => Job(
            id: 'J1',
            title: 'Role',
            company: 'Acme',
            city: city,
            experience: exp,
            postedOn: '2026-11-15',
            url: 'https://jobs.example.com/1',
          );

      expect(makeJob('Fresher').experienceTier, ExperienceTier.fresher);
      expect(
          makeJob('Freshers welcome').experienceTier, ExperienceTier.fresher);
      expect(makeJob('0 to 1 year').experienceTier, ExperienceTier.fresher);
      expect(makeJob('0-2 yrs').experienceTier, ExperienceTier.fresher);
      expect(makeJob('Internship').experienceTier, ExperienceTier.internship);
      expect(makeJob('1-3 years').experienceTier, ExperienceTier.entryLevel);
      expect(makeJob('2+ years').experienceTier, ExperienceTier.experienced);
      expect(makeJob('3-5 years').isFresherFriendly, isFalse);
      expect(makeJob('5+ years').isFresherFriendly, isFalse);
      expect(makeJob('Fresher', city: 'Remote').isRemote, isTrue);
    });
  });

  group('ApiConfig', () {
    test('normalizes and validates emulator, localhost, and LAN URLs', () {
      expect(
        ApiConfig.normalizeBaseUrl(' http://10.0.2.2:8000/// '),
        'http://10.0.2.2:8000',
      );
      expect(
        ApiConfig.normalizeBaseUrl('http://localhost:8000/jobs/'),
        'http://localhost:8000',
      );
      expect(ApiConfig.isValidBaseUrl('http://10.0.2.2:8000'), isTrue);
      expect(ApiConfig.isValidBaseUrl('http://127.0.0.1:8000'), isTrue);
      expect(ApiConfig.isValidBaseUrl('http://192.168.1.42:8000'), isTrue);
      expect(ApiConfig.isValidBaseUrl('https://api.beep.dev'), isTrue);
      expect(ApiConfig.isValidBaseUrl('ftp://127.0.0.1:8000'), isFalse);
      expect(ApiConfig.isValidBaseUrl('not-a-url'), isFalse);
    });

    test('does not default to localhost in production web builds', () {
      expect(
        ApiConfig.resolveDefaultBaseUrl(
          isWeb: true,
          isRelease: true,
          envBaseUrl: '',
        ),
        isEmpty,
      );
      expect(
        ApiConfig.resolveDefaultBaseUrl(
          isWeb: true,
          isRelease: true,
          envBaseUrl: 'https://beep-jobs-api.onrender.com/',
        ),
        'https://beep-jobs-api.onrender.com',
      );
      expect(
        ApiConfig.resolveDefaultBaseUrl(
          isWeb: true,
          isRelease: false,
          envBaseUrl: '',
        ),
        ApiConfig.localhostBaseUrl,
      );
      expect(
        ApiConfig.resolveDefaultBaseUrl(
          isWeb: false,
          isRelease: true,
          platform: TargetPlatform.android,
        ),
        ApiConfig.androidEmulatorBaseUrl,
      );
    });
  });
}
