import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/features/authentication/presentation/listener/user_login_page.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:firebase_core/firebase_core.dart';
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider()),
      ],
      child: MaterialApp(
        title: 'VIVA – Feel the Music',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        routes: AppRoutes.routes,
        home: const UserLoginPage(),
      ),
    );
  }
}
