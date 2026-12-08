import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/features/artist_view_profile/presentation/screens/artist_view_profile_screen.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_about_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_community_card.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_cover_header.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_info_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_updates_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/popular_songs_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/upcoming_events_section.dart';

void main() {
  Widget buildTestableScreen({Size size = const Size(390, 844)}) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        routes: AppRoutes.routes,
        home: const ArtistViewProfileScreen(),
      ),
    );
  }

  group('ArtistViewProfileScreen Tests', () {
    testWidgets('renders all modular sections and Lana Del Rey content',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen());

      // Modular section widgets
      expect(find.byType(ArtistCoverHeader), findsOneWidget);
      expect(find.byType(ArtistInfoSection), findsOneWidget);
      expect(find.byType(ArtistAboutSection), findsOneWidget);
      expect(find.byType(PopularSongsSection), findsOneWidget);
      expect(find.byType(ArtistUpdatesSection), findsOneWidget);
      expect(find.byType(ArtistCommunityCard), findsOneWidget);
      expect(find.byType(UpcomingEventsSection), findsOneWidget);

      // Core Lana Del Rey content
      expect(find.text('VIVA'), findsOneWidget);
      expect(find.text('ALT POP'), findsOneWidget);
      expect(find.text('Lana Del Rey'), findsWidgets);
      expect(
        find.text('Alternative Pop / Indie Pop • 128K followers'),
        findsOneWidget,
      );
      expect(find.text('Summertime Sadness'), findsOneWidget);
      expect(find.text('Young and Beautiful'), findsOneWidget);
      expect(find.text('Video Games'), findsOneWidget);
      expect(find.text('Born to Die'), findsOneWidget);
      expect(find.text('Lana Del Rey Community'), findsOneWidget);
      expect(find.text('24.8K fans'), findsOneWidget);
    });

    testWidgets('toggles Follow/Following and Join Community/Joined states',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen());

      // Follow button toggles to Following and back
      expect(find.text('Follow'), findsOneWidget);
      await tester.tap(find.text('Follow'));
      await tester.pump();
      expect(find.text('Following'), findsOneWidget);

      await tester.tap(find.text('Following'));
      await tester.pump();
      expect(find.text('Follow'), findsOneWidget);

      // Scroll to community card and toggle Join Community -> Joined
      final joinButton = find.text('Join Community');
      await tester.ensureVisible(joinButton);
      await tester.tap(joinButton);
      await tester.pump();
      expect(find.text('Joined'), findsOneWidget);
    });

    testWidgets('updates like count and opens comment and event bottom sheets',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen());

      // Like count increments locally from 8,412 to 8,413
      expect(find.text('8,412'), findsOneWidget);
      await tester.ensureVisible(find.text('8,412'));
      await tester.tap(find.text('8,412'));
      await tester.pump();
      expect(find.text('8,413'), findsOneWidget);

      // Comment button opens comments sheet
      await tester.tap(find.text('612'));
      await tester.pumpAndSettle();
      expect(find.text('Comments (612)'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // View Event button opens event details sheet
      final viewEventButton = find.text('View Event').first;
      await tester.ensureVisible(viewEventButton);
      await tester.tap(viewEventButton);
      await tester.pumpAndSettle();
      expect(find.text('TICKETS AVAILABLE'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    });

    testWidgets('renders cleanly on compact 320px width without overflow',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableScreen(size: const Size(320, 640)));
      await tester.pumpAndSettle();

      expect(find.byType(ArtistViewProfileScreen), findsOneWidget);
    });
  });
}
