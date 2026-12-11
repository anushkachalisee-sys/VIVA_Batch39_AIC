import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/main.dart';

import 'widget/password_recovery_test.dart';

void main() {
  testWidgets('VIVA App starts up and shows login and mood discovery button', (
    WidgetTester tester,
  ) async {
    // Build the app with test AuthProvider and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: createTestAuthProvider(),
        child: const VivaApp(),
      ),
    );

    // Verify VIVA branding is present.
    expect(find.text('VIVA'), findsWidgets);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Explore Mood Discovery 😌'), findsOneWidget);
  });
}
