import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/features/events/presentation/pages/event_detail_screen.dart';
import 'package:viva/features/events/presentation/pages/event_location_screen.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';

Widget _wrapWithApp(Widget home, {EventProvider? provider}) {
  return ChangeNotifierProvider<EventProvider>.value(
    value: provider ?? EventProvider(),
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      routes: AppRoutes.routes,
      home: home,
    ),
  );
}

void main() {
  testWidgets('EventsDiscoverScreen renders all Figma sections without layout errors', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    expect(find.text('LIVE MUSIC / KATHMANDU'), findsOneWidget);
    expect(find.text('Discover events'), findsOneWidget);
    expect(find.text('Luna Rae — Live in Kathmandu'), findsOneWidget);
    expect(find.text('Neon Valley Festival'), findsOneWidget);
    expect(find.text('The Wild Hours — Afterglow'), findsOneWidget);
    expect(find.text('Going to a show?'), findsOneWidget);
    expect(find.text('Find a buddy'), findsOneWidget);
  });

  testWidgets('EventsDiscoverScreen renders cleanly on compact 320px width', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Discover events'), findsOneWidget);
    expect(find.text('Find a buddy'), findsOneWidget);
  });

  testWidgets('EventsDiscoverScreen filters by category chip and search query', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    // Tap Festivals chip -> Luna Rae (Concerts) hidden, Neon Valley Festival visible
    await tester.tap(find.text('Festivals'));
    await tester.pumpAndSettle();
    expect(find.text('Luna Rae — Live in Kathmandu'), findsNothing);
    expect(find.text('Neon Valley Festival'), findsOneWidget);

    // Tap Nearby chip -> all back
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
    expect(find.text('Luna Rae — Live in Kathmandu'), findsOneWidget);

    // Search for "Purple Haze" -> only The Wild Hours — Afterglow remains
    await tester.enterText(find.byType(TextField), 'Purple Haze');
    await tester.pumpAndSettle();
    expect(find.text('The Wild Hours — Afterglow'), findsOneWidget);
    expect(find.text('Neon Valley Festival'), findsNothing);
  });

  testWidgets('Navigates from Discover to Upcoming and filters/sorts/bookmarks', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('See all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.text('EVENTS / KATHMANDU'), findsOneWidget);
    expect(find.text('Upcoming events'), findsOneWidget);
    expect(find.text('3 upcoming events'), findsOneWidget);
    expect(find.text('October'), findsOneWidget);
    expect(find.text('November'), findsOneWidget);

    // Change Date filter to 'This week' -> 2 events in October
    await tester.tap(find.text('Any date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('This week').last);
    await tester.pumpAndSettle();
    expect(find.text('2 upcoming events'), findsOneWidget);
    expect(find.text('November'), findsNothing);

    // Change Sort to 'Latest first' -> Neon Valley Festival (24 Oct) comes before Luna Rae (18 Oct)
    await tester.tap(find.text('Soonest first'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latest first').last);
    await tester.pumpAndSettle();
    final neonY = tester.getTopLeft(find.text('Neon Valley Festival')).dy;
    final lunaY = tester.getTopLeft(find.text('Luna Rae — Live in Kathmandu')).dy;
    expect(neonY, lessThan(lunaY));
  });

  testWidgets('EventDetailScreen renders without layout errors and opens ticket sheet', (tester) async {
    final provider = EventProvider();
    await tester.pumpWidget(
      _wrapWithApp(EventDetailScreen(event: provider.featuredEvent!), provider: provider),
    );
    await tester.pumpAndSettle();

    expect(find.text('Event Details'), findsOneWidget);
    expect(find.text('LIVE CONCERT'), findsOneWidget);
    expect(find.text('Luna Rae — Live in Kathmandu'), findsOneWidget);
    expect(find.text('NPR 2,500'), findsWidgets);
    expect(find.text('Get Tickets'), findsOneWidget);

    // Toggle bookmark from app bar and wait for SnackBar to dismiss
    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pumpAndSettle();
    expect(provider.featuredEvent!.isBookmarked, isTrue);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Open ticket reservation bottom sheet and increment quantity
    await tester.ensureVisible(find.text('Get Tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Get Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Select Ticket Tier'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();
    expect(find.text('NPR 5,000'), findsWidgets);

    await tester.tap(find.text('Confirm Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Successfully booked 2 General Admission ticket(s) for Luna Rae — Live in Kathmandu!'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('EventLocationScreen renders venue details, map preview, and Open in Maps controls', (tester) async {
    final provider = EventProvider();
    final event = provider.featuredEvent!;
    await tester.pumpWidget(
      _wrapWithApp(EventLocationScreen(event: event), provider: provider),
    );
    await tester.pumpAndSettle();

    expect(find.text('Venue & Location'), findsWidgets);
    expect(find.text('Venue Map Preview'), findsOneWidget);
    expect(find.text('Open in Google Maps'), findsOneWidget);
    expect(find.text('Location Information'), findsOneWidget);
    expect(find.text('Directions & Access'), findsOneWidget);
    expect(find.text(event.venue), findsWidgets);

    // Zoom controls test
    await tester.tap(find.byTooltip('Zoom In'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Zoom Out'));
    await tester.pumpAndSettle();
  });
}
