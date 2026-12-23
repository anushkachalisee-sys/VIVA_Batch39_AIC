import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/custom_text_field.dart';
import 'package:viva/features/events/presentation/pages/add_event_screen.dart';
import 'package:viva/features/events/presentation/providers/artist_event_provider.dart';

void main() {
  late List<({String message, NotificationType type})> dispatchedToasts;

  setUp(() {
    AppNotifications.resetForTesting();
    dispatchedToasts = [];
    AppNotifications.testDispatcher = ({
      required String message,
      required NotificationType type,
      required Color backgroundColor,
      required Color textColor,
      required String webBgColor,
      required toastLength,
      required int timeInSecForIosWeb,
    }) async {
      dispatchedToasts.add((message: message, type: type));
    };
  });

  tearDown(() {
    AppNotifications.resetForTesting();
  });

  Widget buildTestApp({
    required Widget home,
    ArtistEventProvider? provider,
    Size size = const Size(390, 844),
  }) {
    final activeProvider = provider ?? ArtistEventProvider();
    return ChangeNotifierProvider<ArtistEventProvider>.value(
      value: activeProvider,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          routes: AppRoutes.routes,
          home: home,
        ),
      ),
    );
  }

  group('Artist Add Event & Event Preview Feature (US38)', () {
    testWidgets('AddEventScreen renders all header elements, cover section, form fields, and action buttons',
        (tester) async {
      await tester.pumpWidget(buildTestApp(home: const AddEventScreen()));

      expect(find.text('Add Event'), findsOneWidget);
      expect(find.text('ARTIST'), findsOneWidget);
      expect(find.text('01 EVENT DETAILS'), findsOneWidget);
      expect(find.text('Step 1 of 2'), findsOneWidget);
      expect(find.text('Event cover'), findsOneWidget);
      expect(find.text('JPG or PNG • Recommended 1600 × 900'), findsOneWidget);
      expect(find.text('Event title *'), findsOneWidget);
      expect(find.text('Event type *'), findsOneWidget);
      expect(find.text('Date *'), findsOneWidget);
      expect(find.text('Start time *'), findsOneWidget);
      expect(find.text('End time *'), findsOneWidget);
      expect(find.text('Description *'), findsOneWidget);
      expect(find.text('Venue *'), findsOneWidget);
      expect(find.text('Ticket type *'), findsOneWidget);
      expect(find.text('Booking URL *'), findsOneWidget);
      expect(find.text('Save Draft'), findsOneWidget);
      expect(find.text('Preview Event'), findsOneWidget);
    });

    testWidgets('AddEventScreen validates required fields and navigates to Preview Event',
        (tester) async {
      final provider = ArtistEventProvider();
      provider.setCoverImagePath(null);

      await tester.pumpWidget(
        buildTestApp(home: const AddEventScreen(), provider: provider),
      );

      // Clear title field
      await tester.enterText(find.byType(CustomTextField).first, '');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Preview Event'));
      await tester.pumpAndSettle();

      expect(find.text('Event title is required'), findsOneWidget);
      expect(
        dispatchedToasts.any((t) => t.type == NotificationType.error),
        isTrue,
      );

      // Enter valid fields
      await tester.enterText(find.byType(CustomTextField).first, 'Summer Fest 2026');
      await tester.enterText(find.byType(CustomTextField).at(1), 'Amazing music festival in Kathmandu.');
      await tester.enterText(find.byType(CustomTextField).at(2), 'Dasharath Rangasala');
      await tester.enterText(find.byType(CustomTextField).at(4), 'https://tickets.example.com/summer-fest');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Preview Event'));
      await tester.pumpAndSettle();

      expect(find.text('Event Preview'), findsOneWidget);
      expect(find.text('02 FAN PREVIEW'), findsOneWidget);
      expect(find.text('Summer Fest 2026'), findsOneWidget);
      expect(find.text('Dasharath Rangasala'), findsOneWidget);
      expect(find.text('Get tickets'), findsOneWidget);
      expect(find.text('Edit Event'), findsOneWidget);
      expect(find.text('Publish Event'), findsOneWidget);
    });

    testWidgets('EventPreviewScreen supports editing, ticket link popup, and successful publishing',
        (tester) async {
      final provider = ArtistEventProvider();
      provider.setCoverImagePath(null);

      await tester.pumpWidget(
        buildTestApp(home: const AddEventScreen(), provider: provider),
      );

      await tester.enterText(find.byType(CustomTextField).first, 'Summer Fest 2026');
      await tester.enterText(find.byType(CustomTextField).at(1), 'Amazing music festival in Kathmandu.');
      await tester.enterText(find.byType(CustomTextField).at(2), 'Dasharath Rangasala');
      await tester.enterText(find.byType(CustomTextField).at(4), 'https://tickets.example.com/summer-fest');
      await tester.pumpAndSettle();

      // Navigate to preview
      await tester.tap(find.text('Preview Event'));
      await tester.pumpAndSettle();

      expect(find.text('Event Preview'), findsOneWidget);

      await tester.ensureVisible(find.text('Get tickets'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get tickets'));
      await tester.pumpAndSettle();
      expect(
        dispatchedToasts.any((t) => t.message.contains('Opening booking link')),
        isTrue,
      );

      await tester.tap(find.text('Edit Event'));
      await tester.pumpAndSettle();
      expect(find.text('Add Event'), findsOneWidget);

      await tester.tap(find.text('Preview Event'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Publish Event'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(provider.isPublished, isTrue);
      expect(
        dispatchedToasts.any((t) => t.message.contains('successfully published')),
        isTrue,
      );
    });
  });
}
