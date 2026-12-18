import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/project_update_screen.dart';
import 'package:viva/features/posts/presentation/screens/photo_post_display_screen.dart';
import 'package:viva/features/posts/presentation/screens/photo_upload_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_post_display_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_upload_screen.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/di/dependency_injection.dart';
import 'features/artist_dashboard/presentation/providers/artist_publishing_provider.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'features/community/presentation/providers/community_provider.dart';
import 'features/events/presentation/providers/event_provider.dart';
import 'features/posts/presentation/providers/post_creation_provider.dart';
import 'features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(
          value: DependencyInjection.authProvider,
        ),
        Provider<MusicPreferenceRepository>.value(
          value: DependencyInjection.musicPreferenceRepository,
        ),
      ],
      child: const VivaApp(),
    ),
  );
}

class VivaApp extends StatelessWidget {
  const VivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
        ChangeNotifierProvider(create: (_) => ArtistPublishingProvider()),
        ChangeNotifierProvider(create: (_) => PostCreationProvider()),
      ],
      child: MaterialApp(
        title: 'VIVA – Feel the Music',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        routes: AppRoutes.routes,
        home: const VideoPostDisplayScreen()
      ),
    );
  }
}
