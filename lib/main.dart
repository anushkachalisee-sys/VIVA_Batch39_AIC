import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/routes/app_routes.dart';
import 'app/startup/startup_auth_gate.dart';
import 'app/theme/app_theme.dart';
import 'core/di/dependency_injection.dart';
import 'features/artist_view_profile/domain/repositories/artist_view_profile_repository.dart';
import 'features/artist_view_profile/presentation/viewmodels/artist_view_profile_viewmodel.dart';
import 'features/authentication/presentation/listener/user_login_page.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'features/events/presentation/providers/event_provider.dart';
import 'features/listener_profile/domain/repositories/listener_profile_repository.dart';
import 'features/listener_profile/presentation/viewmodels/listener_profile_viewmodel.dart';
import 'features/music_discovery/domain/repositories/artist_discovery_repository.dart';
import 'features/music_discovery/domain/repositories/artist_relations_repository.dart';
import 'features/music_discovery/presentation/viewmodels/artist_discovery_viewmodel.dart';
import 'features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';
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
        ChangeNotifierProvider<EventProvider>(
          create: (_) => EventProvider(),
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
        Provider<ArtistDiscoveryRepository>.value(
          value: DependencyInjection.artistDiscoveryRepository,
        ),
        ChangeNotifierProvider<ArtistDiscoveryViewModel>(
          create: (_) => DependencyInjection.createArtistDiscoveryViewModel(),
        ),
        Provider<ArtistRelationsRepository>.value(
          value: DependencyInjection.artistRelationsRepository,
        ),
        ChangeNotifierProxyProvider<AuthProvider, ArtistRelationsViewModel>(
          create: (_) => DependencyInjection.createArtistRelationsViewModel(),
          update: (_, authProvider, viewModel) {
            final vm =
                viewModel ?? DependencyInjection.createArtistRelationsViewModel();
            vm.syncWithAuthenticatedUser(authProvider.currentUser?.uid);
            return vm;
          },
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
      home: Firebase.apps.isEmpty
          ? const UserLoginPage()
          : const StartupAuthGate(),
    );
  }
}
