import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_screen.dart';
import 'package:viva/features/search/presentation/search_screen.dart';
import 'package:viva/firebase_options.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';

void main() async {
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
      home: const MusicPreferencesScreen(),
    );
  }
}
