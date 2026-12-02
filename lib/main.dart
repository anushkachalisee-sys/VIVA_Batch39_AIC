import 'package:flutter/material.dart';
import 'package:viva/features/artist_profile/presentation/artist_profile_setup_screen.dart';
import 'package:viva/features/artist_profile/presentation/edit_artist_profile_screen.dart';
import 'package:viva/features/authentication/presentation/artist/artist_login_page.dart';
import 'package:viva/features/authentication/presentation/listener/user_login_page.dart';
import 'package:viva/features/authentication/presentation/password/forgot_password_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_artists_screen.dart';
import 'package:viva/features/music_discovery/data/models/artist_item.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_screen.dart';
import 'package:viva/features/profile/presentation/listener/pages/edit_profile_screen.dart';
import 'package:viva/features/profile/presentation/listener/pages/listener_profile_page.dart';
import 'package:viva/features/search/presentation/search_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:viva/firebase_options.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'features/authentication/presentation/artist/artist_registration_screen.dart';
import 'features/authentication/presentation/listener/registration_screen.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const VivaApp());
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
      home: const DiscoverArtistsScreen(),
    );
  }
}
