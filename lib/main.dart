// ignore_for_file: unused_import

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/ask_question_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/create_poll_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/fan_questions_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/artist_content_management_screen.dart';
import 'package:viva/features/community/presentation/pages/community_feed_screen.dart';
import 'package:viva/features/community/presentation/pages/user_community_page.dart';
import 'package:viva/features/community_notifications/presentation/providers/community_notification_provider.dart';
import 'package:viva/features/events/presentation/pages/saved_events_screen.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/events/presentation/providers/artist_event_provider.dart';
import 'package:viva/features/music_discovery/data/models/followed_artist_notification_model.dart';
import 'package:viva/features/music_discovery/presentation/pages/followed_artist_notification_detail_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/followed_artist_notifications_screen.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/followed_artist_notification_provider.dart';
import 'package:viva/features/account_settings/presentation/screens/settings_screen.dart';
import 'package:viva/features/search/presentation/search_screen.dart';
import 'app/routes/app_routes.dart';
import 'app/startup/startup_auth_gate.dart';
import 'app/theme/app_theme.dart';
import 'core/di/dependency_injection.dart';
import 'features/account_settings/presentation/screens/my_reports_screen.dart';
import 'features/account_settings/presentation/screens/report_content_screen.dart';
import 'features/account_settings/presentation/screens/report_details_screen.dart';
import 'features/account_settings/presentation/screens/report_model.dart';
import 'features/account_settings/presentation/screens/report_success_screen.dart';
import 'features/artist_dashboard/presentation/create_post_screen.dart';
import 'features/artist_dashboard/presentation/artist_post_provider.dart';
import 'features/artist_dashboard/presentation/pages/artist_poll_results_screen.dart';
import 'features/artist_dashboard/presentation/pages/poll_response_summary_screen.dart';
import 'features/artist_view_profile/domain/repositories/artist_view_profile_repository.dart';
import 'features/artist_view_profile/presentation/viewmodels/artist_view_profile_viewmodel.dart';
import 'features/authentication/presentation/listener/user_login_page.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'features/community/presentation/providers/community_provider.dart';
import 'features/events/presentation/pages/event_location_screen.dart';
import 'features/listener_profile/domain/repositories/listener_profile_repository.dart';
import 'features/listener_profile/presentation/pages/achievements_screen.dart';
import 'features/listener_profile/presentation/pages/earned_badges_screen.dart';
import 'features/listener_profile/presentation/viewmodels/achievements_viewmodel.dart';
import 'features/listener_profile/presentation/viewmodels/listener_profile_viewmodel.dart';
import 'features/music_discovery/domain/repositories/artist_discovery_repository.dart';
import 'features/music_discovery/domain/repositories/artist_relations_repository.dart';
import 'features/music_discovery/presentation/viewmodels/artist_discovery_viewmodel.dart';
import 'features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';
import 'features/artist_profile/presentation/providers/artist_profile_provider.dart';
import 'features/artist_profile/presentation/artist_profile_screen.dart';
import 'features/artist_profile/presentation/edit_artist_profile_screen.dart';
import 'features/music_discovery/data/models/artist_item.dart';
import 'features/listener_profile/presentation/widgets/badge_details_bottom_sheet.dart';
import 'features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'features/search/domain/repositories/search_repository.dart';
import 'features/search/presentation/viewmodels/search_viewmodel.dart';
import 'firebase_options.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

// Toggle to enable local Firebase Emulators during development (false by default for production safety)
const bool kUseFirebaseEmulators = true;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kDebugMode && kUseFirebaseEmulators) {
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    try {
      await FirebaseAuth.instance.useAuthEmulator(host, 9099);
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
      FirebaseFunctions.instance.useFunctionsEmulator(host, 5001);
      debugPrint('Connected to Firebase Local Emulators at $host');
    } catch (e) {
      debugPrint('Failed to connect to Firebase Emulators: $e');
    }
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(
          value: DependencyInjection.authProvider,
        ),
        ChangeNotifierProvider<ArtistProfileProvider>.value(
          value: DependencyInjection.artistProfileProvider,
        ChangeNotifierProvider<ArtistPostProvider>.value(
          value: DependencyInjection.artistPostProvider,
        ),
        Provider<MusicPreferenceRepository>.value(
          value: DependencyInjection.musicPreferenceRepository,
        ),
        Provider<EventRepository>.value(
          value: DependencyInjection.eventRepository,
        ),
        ChangeNotifierProvider<EventProvider>(
          create: (_) => DependencyInjection.createEventProvider(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ArtistEventProvider>(
          create: (_) => DependencyInjection.createArtistEventProvider(),
          update: (_, authProvider, provider) {
            final target =
                provider ?? DependencyInjection.createArtistEventProvider();
            target.syncAuthenticatedArtist(
              artistId: authProvider.currentUser?.uid,
              artistName: authProvider.currentUser?.displayName,
            );
            return target;
          },
        ),
        ChangeNotifierProvider<CommunityProvider>(
          create: (_) => DependencyInjection.createCommunityProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => CommunityNotificationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => FollowedArtistNotificationProvider(),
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
        ChangeNotifierProvider(
          create: (_) => AchievementsViewModel(),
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
        Provider<SearchRepository>.value(
          value: DependencyInjection.searchRepository,
        ),
        ChangeNotifierProvider<SearchViewModel>(
          create: (_) => DependencyInjection.createSearchViewModel(),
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
      home: const SavedEventsScreen(),
      home: const StartupAuthGate(),
      home: const ArtistContentManagementScreen(),
    );
  }
}
