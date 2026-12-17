import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/listener_discovery_screen.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/listener_search_screen.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/similar_taste_profile_screen.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/taste_comparison_screen.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';
import 'package:viva/features/search/presentation/widgets/custom_search_bar.dart';

void main() {
  Widget buildTestApp({Widget? home}) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      routes: AppRoutes.routes,
      home: home ?? const ListenerDiscoveryScreen(),
    );
  }

  group('US09 Music Taste Matching UI', () {
    testWidgets(
      'renders Discover Listeners screen with filters, listener cards, banner, and bottom nav',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        expect(find.text('Discover Listeners'), findsOneWidget);
        expect(
          find.text('Find people with similar music taste ✨'),
          findsOneWidget,
        );
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Most Compatible'), findsOneWidget);
        expect(find.text('Online'), findsOneWidget);
        expect(find.text('Nearby'), findsOneWidget);

        expect(find.text('sophia_23'), findsOneWidget);
        expect(find.text('musicdreamer'), findsOneWidget);
        expect(find.text('94%'), findsOneWidget);
        expect(find.text('Find Your Music Community'), findsOneWidget);

        final bottomNav = tester.widget<ProfileBottomNavigation>(
          find.byType(ProfileBottomNavigation),
        );
        expect(bottomNav.selectedIndex, 1);
      },
    );

    testWidgets('Discovery filter chips filter mock listeners locally', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Online'));
      await tester.pumpAndSettle();
      expect(find.text('sophia_23'), findsOneWidget);
      expect(find.text('rhea_echoes'), findsNothing);

      await tester.tap(find.text('Nearby'));
      await tester.pumpAndSettle();
      expect(find.text('sophia_23'), findsOneWidget);
      expect(find.text('musicdreamer'), findsNothing);

      await tester.tap(find.text('Most Compatible'));
      await tester.pumpAndSettle();
      expect(find.text('sophia_23'), findsOneWidget);
      expect(find.text('arjun_vibes'), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('arjun_vibes'), findsOneWidget);
    });

    testWidgets(
      'tapping search bar on Discovery opens ListenerSearchScreen with initial state and back navigation',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byType(CustomSearchBar));
        await tester.pumpAndSettle();

        expect(find.byType(ListenerSearchScreen), findsOneWidget);
        expect(find.text('Find Your Music People'), findsOneWidget);
        expect(
          find.text('Discover listeners who share your vibe'),
          findsOneWidget,
        );
        expect(
          find.text('Discover people who share your music taste'),
          findsOneWidget,
        );
        expect(find.text('Popular Music Genres'), findsOneWidget);
        expect(find.text('Suggested Listeners'), findsOneWidget);

        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(textField.autofocus, isTrue);

        // Navigate back to ListenerDiscoveryScreen
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(ListenerDiscoveryScreen), findsOneWidget);
      },
    );

    testWidgets(
      'ListenerSearchScreen supports dynamic search by username, display name, bio, genre, and artist',
      (tester) async {
        await tester.pumpWidget(buildTestApp(home: const ListenerSearchScreen()));
        await tester.pumpAndSettle();

        // By username
        await tester.enterText(find.byType(TextField), 'kabi');
        await tester.pumpAndSettle();
        expect(find.text('kabi_music'), findsOneWidget);
        expect(find.text('sophia_23'), findsNothing);

        // By display name
        await tester.enterText(find.byType(TextField), 'Liam Park');
        await tester.pumpAndSettle();
        expect(find.text('musicdreamer'), findsOneWidget);
        expect(find.text('kabi_music'), findsNothing);

        // By bio
        await tester.enterText(find.byType(TextField), 'therapy');
        await tester.pumpAndSettle();
        expect(find.text('sophia_23'), findsOneWidget);
        expect(find.text('musicdreamer'), findsNothing);

        // By favourite genre
        await tester.enterText(find.byType(TextField), 'K-Pop');
        await tester.pumpAndSettle();
        expect(find.text('sophia_23'), findsOneWidget);
        expect(find.text('melody_moon'), findsNothing);

        // By favourite artist
        await tester.enterText(find.byType(TextField), 'Arctic Monkeys');
        await tester.pumpAndSettle();
        expect(find.text('musicdreamer'), findsOneWidget);
        expect(find.text('sophia_23'), findsNothing);
      },
    );

    testWidgets(
      'ListenerSearchScreen supports filter combinations and empty state clear button',
      (tester) async {
        await tester.pumpWidget(buildTestApp(home: const ListenerSearchScreen()));
        await tester.pumpAndSettle();

        expect(find.text('All Listeners'), findsOneWidget);
        expect(find.text('Most Compatible'), findsOneWidget);
        expect(find.text('Online'), findsOneWidget);
        expect(find.text('Same Genres'), findsOneWidget);
        expect(find.text('Same Artists'), findsOneWidget);

        // Combine search query with Online + Same Artists filters
        await tester.enterText(find.byType(TextField), 'Indie');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Online'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Same Artists'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Same Artists'));
        await tester.pumpAndSettle();

        expect(find.text('sophia_23'), findsOneWidget);
        expect(find.text('rhea_echoes'), findsNothing);

        // Empty search state
        await tester.enterText(find.byType(TextField), 'zzznomatch');
        await tester.pumpAndSettle();
        expect(find.text('No listeners found'), findsOneWidget);
        expect(
          find.text('Try searching with another username, artist or genre.'),
          findsOneWidget,
        );
        expect(find.text('Clear Search'), findsOneWidget);

        // Clear Search restores initial state
        await tester.tap(find.text('Clear Search'));
        await tester.pumpAndSettle();
        expect(find.text('Popular Music Genres'), findsOneWidget);
        expect(find.text('Suggested Listeners'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates from Discovery -> Search -> Similar Taste Profile -> Taste Comparison',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Discovery -> Search
        await tester.tap(find.byType(CustomSearchBar));
        await tester.pumpAndSettle();
        expect(find.byType(ListenerSearchScreen), findsOneWidget);

        // Filter by query in Search and open Similar Taste Profile
        await tester.enterText(find.byType(TextField), 'sophia_23');
        await tester.pumpAndSettle();
        await tester.tap(find.text('View Profile').first);
        await tester.pumpAndSettle();

        expect(find.byType(SimilarTasteProfileScreen), findsOneWidget);
        expect(find.text('Sophia Chen'), findsOneWidget);
        expect(find.text('Music Genres'), findsOneWidget);
        expect(find.text('Favourite Artists'), findsOneWidget);
        expect(find.text('Favourite Moods'), findsOneWidget);
        expect(find.text('Common Music Interests'), findsOneWidget);

        // Similar Taste Profile -> Taste Comparison
        await tester.tap(find.text('Compare Taste'));
        await tester.pumpAndSettle();

        expect(find.byType(TasteComparisonScreen), findsOneWidget);
        expect(find.text('Taste Comparison'), findsOneWidget);
        expect(find.text('Shared Genres'), findsOneWidget);
        expect(find.text('Shared Artists'), findsOneWidget);
        expect(find.text('Shared Moods'), findsOneWidget);
        expect(find.text('Different Music Preferences'), findsOneWidget);
      },
    );

    testWidgets('renders cleanly without overflow on compact 320px width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Open Search screen
      await tester.tap(find.byType(CustomSearchBar));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Empty state on compact screen
      await tester.enterText(find.byType(TextField), 'nomatch');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Clear search and open profile + comparison
      await tester.tap(find.text('Clear Search'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View Profile').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Profile').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Compare Taste'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
