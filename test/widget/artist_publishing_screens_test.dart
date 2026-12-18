import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/new_release_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/project_update_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/providers/artist_publishing_provider.dart';
import 'package:viva/features/community/presentation/pages/artist_community_page.dart';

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
    ArtistPublishingProvider? provider,
    Size size = const Size(390, 844),
  }) {
    final activeProvider = provider ?? ArtistPublishingProvider();
    return ChangeNotifierProvider<ArtistPublishingProvider>.value(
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

  group('Artist New Release & Project Update Publishing Screens', () {
    testWidgets('NewReleaseScreen renders all sections and validates required fields',
        (tester) async {
      await tester.pumpWidget(buildTestApp(home: const NewReleaseScreen()));

      expect(find.text('New Release'), findsNWidgets(2));
      expect(find.text('Project Update'), findsOneWidget);
      expect(find.text('ARTIST'), findsOneWidget);
      expect(find.text('LUNA RAE'), findsOneWidget);
      expect(find.byIcon(Icons.verified), findsOneWidget);
      expect(find.text('Posting to your community'), findsOneWidget);
      expect(find.text('Release artwork'), findsOneWidget);
      expect(find.text('Upload cover'), findsOneWidget);
      expect(find.text('0 / 2,000'), findsOneWidget);
      expect(find.text('Listening link'), findsOneWidget);
      expect(find.text('Public post'), findsWidgets);
      expect(find.text('Save Draft'), findsOneWidget);
      expect(find.text('Publish Release'), findsOneWidget);

      // Tapping Publish Release with empty fields shows validation messages
      await tester.tap(find.text('Publish Release'));
      await tester.pumpAndSettle();

      expect(find.text('Release title is required'), findsOneWidget);
      expect(find.text('Select a type'), findsOneWidget);
      expect(find.text('Select a date'), findsOneWidget);
      expect(find.text('Announcement is required'), findsOneWidget);
      expect(
        dispatchedToasts.any((t) => t.type == NotificationType.error),
        isTrue,
      );
    });

    testWidgets('NewReleaseScreen supports artwork pick/replace, dropdown, date picker, counter, expandables, draft, and publish',
        (tester) async {
      final provider = ArtistPublishingProvider();
      await tester.pumpWidget(
        buildTestApp(home: const NewReleaseScreen(), provider: provider),
      );

      // 1. Upload & Replace artwork
      await tester.tap(find.text('Upload cover'));
      await tester.pumpAndSettle();
      expect(find.text('Release artwork'), findsWidgets);

      // Pick first gallery image
      await tester.tap(
        find.descendant(
          of: find.byType(GridView),
          matching: find.byType(GestureDetector),
        ).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Replace cover'), findsOneWidget);
      expect(provider.releaseArtworkPath, isNotNull);

      // 2. Enter title & announcement (live character counter updates)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Midnight Dreams'),
        'Midnight Dreams',
      );
      const announcement = 'Midnight Dreams drops soon for all of you.';
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              (w.decoration?.hintText?.contains('Midnight Dreams drops') ?? false),
        ),
        announcement,
      );
      await tester.pump();
      expect(find.text('${announcement.length} / 2,000'), findsOneWidget);

      // 3. Select Release type dropdown (EP)
      await tester.ensureVisible(
        find.byType(DropdownButtonFormField<ReleaseType>),
      );
      await tester.tap(find.byType(DropdownButtonFormField<ReleaseType>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EP').last);
      await tester.pumpAndSettle();
      expect(provider.releaseType, ReleaseType.ep);

      // 4. Pick Release date via calendar icon
      await tester.ensureVisible(find.byIcon(Icons.calendar_today_outlined));
      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(provider.releaseDate, isNotNull);

      // 5. Expand Listening link via link icon and enter URL
      await tester.ensureVisible(find.byIcon(Icons.link_rounded));
      await tester.tap(find.byIcon(Icons.link_rounded));
      await tester.pumpAndSettle();
      expect(provider.isListeningLinkExpanded, isTrue);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'viva.fm/s/midnight-dreams'),
        'viva.fm/s/midnight-dreams',
      );
      await tester.pump();
      expect(find.text('viva.fm/s/midnight-dreams'), findsWidgets);

      // 6. Expand Public post via globe icon and change visibility
      await tester.ensureVisible(find.byIcon(Icons.public_rounded));
      await tester.tap(find.byIcon(Icons.public_rounded));
      await tester.pumpAndSettle();
      expect(provider.isReleaseVisibilityExpanded, isTrue);

      await tester.ensureVisible(find.text('Followers only'));
      await tester.tap(find.text('Followers only'));
      await tester.pumpAndSettle();
      expect(provider.releaseVisibility, PostVisibility.followersOnly);

      // 7. Save Draft preserves info and shows banner + toast
      await tester.tap(find.text('Save Draft'));
      await tester.pump();
      expect(provider.releaseDraftSavedAt, isNotNull);
      expect(find.text('Draft saved locally'), findsOneWidget);
      expect(
        dispatchedToasts.any(
          (t) =>
              t.type == NotificationType.success &&
              t.message.contains('draft saved'),
        ),
        isTrue,
      );

      // 8. Publish Release succeeds when all required fields are valid
      await tester.tap(find.text('Publish Release'));
      await tester.pumpAndSettle();
      expect(provider.publishedReleases.length, 1);
      expect(provider.publishedReleases.first.title, 'Midnight Dreams');
      expect(provider.publishedReleases.first.releaseType, ReleaseType.ep);
      expect(
        dispatchedToasts.any(
          (t) =>
              t.type == NotificationType.success &&
              t.message.contains('Midnight Dreams published'),
        ),
        isTrue,
      );
    });

    testWidgets('Switching between New Release and Project Update preserves form state',
        (tester) async {
      final provider = ArtistPublishingProvider();
      await tester.pumpWidget(
        buildTestApp(home: const NewReleaseScreen(), provider: provider),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Midnight Dreams'),
        'Eclipse',
      );
      await tester.pump();

      // Switch to Project Update
      await tester.tap(find.text('Project Update'));
      await tester.pumpAndSettle();
      expect(find.text('Project name *'), findsOneWidget);
      expect(find.text('Milestone *'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Neon Bloom EP'),
        'Neon Bloom Deluxe EP',
      );
      await tester.pump();

      // Switch back to New Release — title is still preserved
      await tester.tap(find.text('New Release'));
      await tester.pumpAndSettle();
      expect(find.text('Eclipse'), findsOneWidget);

      // Switch back to Project Update — project name is still preserved
      await tester.tap(find.text('Project Update'));
      await tester.pumpAndSettle();
      expect(find.text('Neon Bloom Deluxe EP'), findsOneWidget);
    });

    testWidgets('ProjectUpdateScreen supports milestones, media count, song/link attachment, validation, draft, and publish',
        (tester) async {
      final provider = ArtistPublishingProvider();
      await tester.pumpWidget(
        buildTestApp(home: const ProjectUpdateScreen(), provider: provider),
      );

      expect(find.text('0 photos attached · optional'), findsOneWidget);
      expect(find.text('Upload photo'), findsOneWidget);
      expect(find.text('Attach a song or link'), findsOneWidget);

      // Validate empty submit
      await tester.tap(find.text('Publish Update'));
      await tester.pumpAndSettle();
      expect(find.text('Project name is required'), findsOneWidget);
      expect(find.text('Milestone is required'), findsOneWidget);
      expect(find.text('Project update details are required'), findsOneWidget);

      // Fill project name and update text
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Neon Bloom EP'),
        'Neon Bloom EP',
      );
      const updateText = 'Finished first round of vocals in the studio tonight.';
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              (w.decoration?.hintText?.contains('first round of vocals') ?? false),
        ),
        updateText,
      );
      await tester.pump();
      expect(find.text('${updateText.length} / 2,000'), findsOneWidget);

      // Select Milestone dropdown (verify all 6 options exist and pick Mixing)
      await tester.tap(find.byType(DropdownButtonFormField<ProjectMilestone>));
      await tester.pumpAndSettle();
      for (final milestone in ProjectMilestone.values) {
        expect(find.text(milestone.label), findsWidgets);
      }
      await tester.tap(find.text('Mixing').last);
      await tester.pumpAndSettle();
      expect(provider.projectMilestone, ProjectMilestone.mixing);

      // Upload project media photo -> count updates to 1 photo attached
      await tester.ensureVisible(find.text('Upload photo'));
      await tester.tap(find.text('Upload photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
        of: find.byType(GridView),
        matching: find.byType(GestureDetector),
      ).first);
      await tester.pumpAndSettle();
      expect(find.text('1 photo attached · optional'), findsOneWidget);
      expect(find.text('Replace photo'), findsOneWidget);

      // Tap '+' icon on Attach a song or link -> attach a song
      await tester.ensureVisible(find.byIcon(Icons.add_rounded));
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Select Song'), findsOneWidget);
      expect(find.text('Paste Link'), findsOneWidget);

      // Switch to Paste Link tab, paste link, attach
      await tester.tap(find.text('Paste Link'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'https://viva.fm/s/neon-bloom'),
        'https://viva.fm/s/neon-bloom',
      );
      await tester.tap(find.text('Attach Link'));
      await tester.pumpAndSettle();
      expect(provider.attachedSongOrLink, isNotNull);
      expect(find.text('https://viva.fm/s/neon-bloom'), findsOneWidget);

      // Remove attachment via close button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(provider.attachedSongOrLink, isNull);

      // Re-attach via music note icon with a sample song
      await tester.tap(find.byIcon(Icons.music_note_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Midnight Dreams').first);
      await tester.pumpAndSettle();
      expect(provider.attachedSongOrLink?.title, 'Midnight Dreams');

      // Save draft & Publish update
      await tester.tap(find.text('Save Draft'));
      await tester.pump();
      expect(provider.projectDraftSavedAt, isNotNull);

      await tester.tap(find.text('Publish Update'));
      await tester.pumpAndSettle();
      expect(provider.publishedUpdates.length, 1);
      expect(provider.publishedUpdates.first.projectName, 'Neon Bloom EP');
      expect(provider.publishedUpdates.first.milestone, ProjectMilestone.mixing);
    });

    testWidgets('No RenderFlex overflow on compact 320px Android screen',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          home: const NewReleaseScreen(),
          size: const Size(320, 568),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Project Update'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('ArtistCommunityPage navigates to NewReleaseScreen and ProjectUpdateScreen',
        (tester) async {
      await tester.pumpWidget(buildTestApp(home: const ArtistCommunityPage()));

      await tester.ensureVisible(find.text('New Release'));
      await tester.tap(find.text('New Release'));
      await tester.pumpAndSettle();
      expect(find.text('Publish Release'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Project Update'));
      await tester.tap(find.text('Project Update'));
      await tester.pumpAndSettle();
      expect(find.text('Publish Update'), findsOneWidget);
    });
  });
}
