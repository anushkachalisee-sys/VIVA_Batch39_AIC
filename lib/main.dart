import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/di/dependency_injection.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'features/events/presentation/providers/event_provider.dart';
import 'features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'package:viva/features/artist_dashboard/presentation/comment_reply_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/artist_fan_interactions_screen.dart';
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
        ChangeNotifierProvider(
          create: (_) => EventProvider(),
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
      home: ArtistFanInteractionsScreen(
      ),
    );
  }
}
