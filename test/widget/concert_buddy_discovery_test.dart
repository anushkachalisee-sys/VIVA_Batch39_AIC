import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/features/events/presentation/pages/concert_buddies_screen.dart';
import 'package:viva/features/events/presentation/widgets/attendee_filter_chip.dart';

Widget _wrapWithApp(Widget home) {
  return MaterialApp(
    theme: AppTheme.darkTheme,
    routes: AppRoutes.routes,
    home: home,
  );
}

void main() {
  testWidgets('ConcertBuddiesScreen renders header, concert card, search, filters, and attendees', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const ConcertBuddiesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Concert buddies'), findsOneWidget);
    expect(find.text('Meet people going to your show.'), findsOneWidget);
    expect(find.text('YOUR CONCERT'), findsOneWidget);
    expect(find.text('Live in Kathmandu'), findsOneWidget);
    expect(find.text('Purple Haze, Thamel'), findsOneWidget);
    expect(find.text('Search by name or artist'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Shared taste'), findsOneWidget);
    expect(find.widgetWithText(AttendeeFilterChip, 'Going solo'), findsOneWidget);
    expect(find.text('Pre-show'), findsOneWidget);
    expect(find.text('Going to this show'), findsOneWidget);
    expect(find.text('Maya Shrestha'), findsOneWidget);
    expect(find.text('Kabir Nepal'), findsOneWidget);
    expect(find.text('Rhea Das'), findsOneWidget);
  });

  testWidgets('ConcertBuddiesScreen search and filter interaction', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const ConcertBuddiesScreen()));
    await tester.pumpAndSettle();

    // Filter by 'Going solo' chip -> Maya Shrestha (Going solo) visible, Kabir/Rhea hidden
    await tester.tap(find.widgetWithText(AttendeeFilterChip, 'Going solo'));
    await tester.pumpAndSettle();
    expect(find.text('Maya Shrestha'), findsOneWidget);
    expect(find.text('Kabir Nepal'), findsNothing);

    // Tap 'All' chip to reset
    await tester.tap(find.widgetWithText(AttendeeFilterChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Kabir Nepal'), findsOneWidget);

    // Search by name 'Maya'
    await tester.enterText(find.byType(TextField), 'Maya');
    await tester.pumpAndSettle();
    expect(find.text('Maya Shrestha'), findsOneWidget);
    expect(find.text('Kabir Nepal'), findsNothing);
  });

  testWidgets('Tapping attendee opens AttendeeProfileScreen and Send Buddy Request works', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const ConcertBuddiesScreen()));
    await tester.pumpAndSettle();

    // Tap Maya Shrestha
    await tester.tap(find.text('Maya Shrestha'));
    await tester.pumpAndSettle();

    expect(find.text('Attendee profile'), findsOneWidget);
    expect(find.text('Kathmandu'), findsOneWidget);
    expect(find.text('Shared music taste'), findsOneWidget);
    expect(find.text("You're both going"), findsOneWidget);
    expect(find.text('Send buddy request'), findsOneWidget);

    // Tap Send buddy request
    await tester.tap(find.text('Send buddy request'));
    await tester.pumpAndSettle();

    expect(find.text('Request Sent'), findsOneWidget);
    expect(find.text('Buddy request sent successfully!'), findsOneWidget);
  });
}
