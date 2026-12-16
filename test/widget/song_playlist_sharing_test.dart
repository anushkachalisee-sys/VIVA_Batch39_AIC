import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/features/sharing/data/models/shared_playlist_model.dart';
import 'package:viva/features/sharing/data/models/shared_song_model.dart';
import 'package:viva/features/sharing/presentation/pages/shared_playlist_screen.dart';
import 'package:viva/features/sharing/presentation/pages/shared_song_screen.dart';
import 'package:viva/features/sharing/presentation/widgets/share_playlist_bottom_sheet.dart';
import 'package:viva/features/sharing/presentation/widgets/share_song_bottom_sheet.dart';

void main() {
  group('Song & Playlist Sharing Feature Tests', () {
    testWidgets('ShareSongBottomSheet displays song details and share options', (tester) async {
      final sampleSong = SharedSongModel.defaultSample();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: ShareSongBottomSheet(song: sampleSong),
          ),
        ),
      );

      expect(find.text('Share this song'), findsOneWidget);
      expect(find.text('Midnight Dreams'), findsWidgets);
      expect(find.text('Copy Link'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
      expect(find.text('Community'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      expect(find.text('viva.fm/s/midnight-dreams'), findsOneWidget);
      expect(find.text('Anyone with the link can open this song.'), findsOneWidget);
    });

    testWidgets('SharedSongScreen displays full song preview, about section and player', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      final sampleSong = SharedSongModel.defaultSample();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: SharedSongScreen(song: sampleSong),
        ),
      );

      expect(find.text('Shared song'), findsOneWidget);
      expect(find.text('Shared by Anushka'), findsOneWidget);
      expect(find.text('SONG'), findsOneWidget);
      expect(find.text('Midnight Dreams'), findsWidgets);
      expect(find.text('Luna Rae · Single · 3:42'), findsOneWidget);
      expect(find.text('About this song'), findsOneWidget);
      expect(find.text('Save Song'), findsOneWidget);
      expect(find.text('Play Song'), findsOneWidget);

      // Tap play preview
      final playPreviewFinder = find.byIcon(Icons.play_arrow_rounded);
      expect(playPreviewFinder, findsWidgets);
      await tester.tap(playPreviewFinder.first, warnIfMissed: false);
      await tester.pump();
      expect(find.byIcon(Icons.pause_rounded), findsWidgets);
    });

    testWidgets('SharePlaylistBottomSheet displays playlist details and share options', (tester) async {
      final samplePlaylist = SharedPlaylistModel.defaultSample();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SharePlaylistBottomSheet(playlist: samplePlaylist),
          ),
        ),
      );

      expect(find.text('Share this playlist'), findsOneWidget);
      expect(find.text('After Hours'), findsWidgets);
      expect(find.text('Curated by Anushka · 8 songs'), findsOneWidget);
      expect(find.text('Copy Link'), findsOneWidget);
      expect(find.text('viva.fm/p/after-hours'), findsOneWidget);
      expect(find.text('Anyone with the link can open this playlist.'), findsOneWidget);
    });

    testWidgets('SharedPlaylistScreen displays tracklist and playlist details', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      final samplePlaylist = SharedPlaylistModel.defaultSample();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: SharedPlaylistScreen(playlist: samplePlaylist),
        ),
      );

      expect(find.text('Shared playlist'), findsOneWidget);
      expect(find.text('Shared by Anushka'), findsOneWidget);
      expect(find.text('PLAYLIST'), findsOneWidget);
      expect(find.text('After Hours'), findsWidgets);
      expect(find.text('Curated by Anushka · 8 songs · 29 min'), findsOneWidget);
      expect(find.text('Tracklist'), findsOneWidget);
      expect(find.text('Midnight Dreams'), findsWidgets);
      expect(find.text('Neon Bloom'), findsOneWidget);
      expect(find.text('Violet Weather'), findsOneWidget);
      expect(find.text('Save Playlist'), findsOneWidget);
      expect(find.text('Play Playlist'), findsOneWidget);
    });
  });
}
