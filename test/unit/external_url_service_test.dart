import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:viva/core/di/dependency_injection.dart';
import 'package:viva/core/services/external_url_service.dart';
import 'package:viva/features/events/data/models/event_model.dart';

void main() {
  group('UrlLauncherExternalUrlService', () {
    test('launches valid HTTPS URL using LaunchMode.externalApplication',
        () async {
      Uri? checkedUri;
      Uri? launchedUri;
      LaunchMode? usedMode;

      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (uri) async {
          checkedUri = uri;
          return true;
        },
        launchUrlFn: (uri, {mode = LaunchMode.platformDefault}) async {
          launchedUri = uri;
          usedMode = mode;
          return true;
        },
      );

      final result = await service.launchExternalUrl(
        'https://tickets.example.com/luna-rae?tier=vip',
      );

      expect(result.isSuccess, isTrue);
      expect(
        result.launchedUri.toString(),
        'https://tickets.example.com/luna-rae?tier=vip',
      );
      expect(result.errorMessage, isNull);
      expect(checkedUri, result.launchedUri);
      expect(launchedUri, result.launchedUri);
      expect(usedMode, LaunchMode.externalApplication);
    });

    test('launches valid HTTP URL', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      final result = await service.launchExternalUrl(
        '  http://tickets.example.com/event/123  ',
      );

      expect(result.isSuccess, isTrue);
      expect(
        result.launchedUri.toString(),
        'http://tickets.example.com/event/123',
      );
      expect(service.isValidHttpUrl('http://tickets.example.com/event/123'),
          isTrue);
    });

    test('rejects empty URL', () async {
      var canLaunchCalled = false;
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async {
          canLaunchCalled = true;
          return true;
        },
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      final result = await service.launchExternalUrl('   ');

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.empty);
      expect(result.errorMessage, isNotEmpty);
      expect(canLaunchCalled, isFalse);
    });

    test('rejects missing (null) URL', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      final result = await service.launchExternalUrl(null);

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.empty);
      expect(service.isValidHttpUrl(null), isFalse);
    });

    test('rejects malformed URLs', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      for (final malformed in [
        'not-a-url',
        'tickets.example.com/event',
        'https://tickets example.com',
        'http://[::1',
      ]) {
        final result = await service.launchExternalUrl(malformed);
        expect(result.isSuccess, isFalse, reason: 'Expected failure for $malformed');
        expect(
          result.failureReason,
          ExternalUrlFailureReason.malformed,
          reason: 'Expected malformed for $malformed',
        );
      }
    });

    test('rejects invalid schemes (javascript, ftp, file)', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      for (final url in [
        'javascript:alert(1)',
        'ftp://files.example.com/tickets.pdf',
        'file:///etc/passwd',
        'mailto:tickets@example.com',
      ]) {
        final result = await service.launchExternalUrl(url);
        expect(result.isSuccess, isFalse, reason: 'Expected failure for $url');
        expect(
          result.failureReason,
          ExternalUrlFailureReason.invalidScheme,
          reason: 'Expected invalidScheme for $url',
        );
      }
    });

    test('rejects URLs with missing host', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      for (final url in [
        'https://',
        'http:///tickets',
        'https://:8080/path',
      ]) {
        final result = await service.launchExternalUrl(url);
        expect(result.isSuccess, isFalse, reason: 'Expected failure for $url');
        expect(
          result.failureReason,
          ExternalUrlFailureReason.missingHost,
          reason: 'Expected missingHost for $url',
        );
      }
    });

    test('rejects legacy placeholder ticket URL', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      final result = await service.launchExternalUrl(
        EventModel.legacyPlaceholderTicketUrl,
      );

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.placeholder);
      expect(
        service.isValidHttpUrl('${EventModel.legacyPlaceholderTicketUrl}/'),
        isFalse,
      );
    });

    test('returns failure when URL cannot be launched', () async {
      var launchCalled = false;
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => false,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async {
          launchCalled = true;
          return true;
        },
      );

      final result = await service.launchExternalUrl(
        'https://tickets.example.com/luna-rae',
      );

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.cannotLaunch);
      expect(result.errorMessage, isNotEmpty);
      expect(launchCalled, isFalse);
    });

    test('handles launchUrl returning false without throwing', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => false,
      );

      final result = await service.launchExternalUrl(
        'https://tickets.example.com/luna-rae',
      );

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.launchFailed);
      expect(result.errorMessage, isNotEmpty);
    });

    test('handles launch exception without crashing', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async {
          throw Exception('Platform channel error');
        },
      );

      final result = await service.launchExternalUrl(
        'https://tickets.example.com/luna-rae',
      );

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.launchFailed);
      expect(result.errorMessage, isNotEmpty);
    });

    test('handles canLaunchUrl exception without crashing', () async {
      final service = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => throw StateError('No handler'),
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => true,
      );

      final result = await service.launchExternalUrl(
        'https://tickets.example.com/luna-rae',
      );

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.launchFailed);
    });
  });

  group('EventModel ticketUrl placeholder handling', () {
    test('defaults missing ticketUrl to empty string and reports hasTicketUrl false', () {
      final event = EventModel(
        eventId: 'evt_1',
        eventName: 'Test Event',
        artistName: 'Test Artist',
        eventImage: '',
        eventDate: '18 Oct',
        eventTime: '7:00 PM',
        venue: 'Venue',
        location: 'Kathmandu',
        category: 'Concerts',
        description: 'Desc',
        ticketPrice: 1000,
        monthGroup: 'October',
      );

      expect(event.ticketUrl, '');
      expect(event.hasTicketUrl, isFalse);
    });

    test('fromMap normalizes null and legacy placeholder ticketUrl to empty string', () {
      final withNull = EventModel.fromMap({
        'eventId': 'evt_1',
        'eventName': 'Test',
      });
      final withPlaceholder = EventModel.fromMap({
        'eventId': 'evt_2',
        'eventName': 'Test 2',
        'ticketUrl': EventModel.legacyPlaceholderTicketUrl,
      });
      final withRealUrl = EventModel.fromMap({
        'eventId': 'evt_3',
        'eventName': 'Test 3',
        'ticketUrl': 'https://tickets.example.com/show',
      });

      expect(withNull.ticketUrl, '');
      expect(withNull.hasTicketUrl, isFalse);

      expect(withPlaceholder.ticketUrl, '');
      expect(withPlaceholder.hasTicketUrl, isFalse);

      expect(withRealUrl.ticketUrl, 'https://tickets.example.com/show');
      expect(withRealUrl.hasTicketUrl, isTrue);
    });
  });

  group('DependencyInjection ExternalUrlService', () {
    tearDown(DependencyInjection.reset);

    test('provides singleton ExternalUrlService', () {
      final first = DependencyInjection.externalUrlService;
      final second = DependencyInjection.externalUrlService;

      expect(first, isA<UrlLauncherExternalUrlService>());
      expect(identical(first, second), isTrue);
    });
  });
}
