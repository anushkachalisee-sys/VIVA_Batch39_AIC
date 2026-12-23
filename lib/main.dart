import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/features/community/presentation/pages/community_feed_screen.dart';
import 'package:viva/features/community_notifications/presentation/providers/community_notification_provider.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/events/presentation/providers/artist_event_provider.dart';

import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/di/dependency_injection.dart';
import 'features/artist_view_profile/domain/repositories/artist_view_profile_repository.dart';
import 'features/artist_view_profile/presentation/viewmodels/artist_view_profile_viewmodel.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'features/community/presentation/providers/community_provider.dart';
import 'features/listener_profile/domain/repositories/listener_profile_repository.dart';
import 'features/listener_profile/presentation/viewmodels/listener_profile_viewmodel.dart';
import 'features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(
          value: DependencyInjection.authProvider,
        ),
        Provider<MusicPreferenceRepository>.value(
          value: DependencyInjection.musicPreferenceRepository,
        ),
        ChangeNotifierProvider(
          create: (_) => EventProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ArtistEventProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => CommunityProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => CommunityNotificationProvider(),
        ),
        Provider<ListenerProfileRepository>.value(
          value: DependencyInjection.listenerProfileRepository,
        ),
        Provider<ArtistViewProfileRepository>.value(
          value: DependencyInjection.artistViewProfileRepository,
        ),
        ChangeNotifierProvider<ArtistViewProfileViewModel>(
          create: (_) => DependencyInjection.createArtistViewProfileViewModel(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ListenerProfileViewModel>(
          create: (_) => DependencyInjection.createListenerProfileViewModel(),
          update: (_, authProvider, viewModel) {
            final vm =
                viewModel ?? DependencyInjection.createListenerProfileViewModel();
            vm.syncWithAuthenticatedUser(authProvider.currentUser?.uid);
            return vm;
          },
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
    return MaterialApp(
      title: 'VIVA – Feel the Music',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routes: AppRoutes.routes,
      home: const CommunityFeedScreen(),
    );
  }
}
