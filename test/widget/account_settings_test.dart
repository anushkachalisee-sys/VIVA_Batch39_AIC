import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/account_settings/presentation/screens/change_password_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/password_updated_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/privacy_settings_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/settings_screen.dart';
import 'package:viva/features/profile/presentation/listener/pages/listener_profile_page.dart';
import 'package:viva/features/profile/presentation/listener/widgets/profile_bottom_navigation.dart';

void main() {
  final capturedNotifications = <({String message, NotificationType type})>[];

  setUp(() {
    capturedNotifications.clear();
    AppNotifications.resetForTesting();
    var currentNow = DateTime(2026, 1, 1, 12, 0, 0);
    AppNotifications.clock = () {
      currentNow = currentNow.add(const Duration(seconds: 5));
      return currentNow;
    };
    AppNotifications.testDispatcher = ({
      required String message,
      required NotificationType type,
      required Color backgroundColor,
      required Color textColor,
      required String webBgColor,
      required toastLength,
      required int timeInSecForIosWeb,
    }) async {
      capturedNotifications.add((message: message, type: type));
    };
  });

  tearDown(() {
    AppNotifications.resetForTesting();
  });

  Widget buildTestApp({Widget? home}) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      routes: AppRoutes.routes,
      home: home ?? const SettingsScreen(),
    );
  }

  group('US23 Account Settings & Privacy UI', () {
    testWidgets(
      'Profile Page navigates to Settings, and Settings displays only Privacy Settings and Change Password',
      (tester) async {
        await tester.pumpWidget(buildTestApp(home: const ListenerProfilePage()));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Privacy Settings'), findsOneWidget);
        expect(
          find.text('Control who can see your activity'),
          findsOneWidget,
        );
        expect(find.text('Change Password'), findsOneWidget);
        expect(find.text('Update your password'), findsOneWidget);

        // Must not contain Profile Settings / Edit Profile options
        expect(find.text('Profile Settings'), findsNothing);
        expect(find.text('Edit Profile'), findsNothing);

        final bottomNav = tester.widget<ProfileBottomNavigation>(
          find.byType(ProfileBottomNavigation),
        );
        expect(bottomNav.selectedIndex, 4);

        // Navigate back to Profile Page
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.byType(ListenerProfilePage), findsOneWidget);
      },
    );

    testWidgets(
      'Settings navigates to Privacy Settings and back, and handles Public/Private + switches',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Privacy Settings'));
        await tester.pumpAndSettle();

        expect(find.byType(PrivacySettingsScreen), findsOneWidget);
        expect(find.text('Privacy Settings'), findsOneWidget);
        expect(find.text('Profile Visibility'), findsOneWidget);
        expect(find.text('Public'), findsOneWidget);
        expect(find.text('Private'), findsOneWidget);
        expect(find.text('Show Listening Activity'), findsOneWidget);
        expect(find.text('Show Online Status'), findsOneWidget);
        expect(
          find.text(
            'You can always change these settings later in your account settings.',
          ),
          findsOneWidget,
        );

        // Toggle Public -> Private -> Public
        await tester.tap(find.text('Private'));
        await tester.pumpAndSettle();
        expect(
          capturedNotifications.any(
            (n) => n.message == 'Profile visibility set to Private',
          ),
          isTrue,
        );

        await tester.tap(find.text('Public'));
        await tester.pumpAndSettle();
        expect(
          capturedNotifications.any(
            (n) => n.message == 'Profile visibility set to Public',
          ),
          isTrue,
        );

        // Toggle switches (both start true)
        final switches = find.byType(Switch);
        expect(switches, findsNWidgets(2));
        expect(tester.widget<Switch>(switches.at(0)).value, isTrue);
        expect(tester.widget<Switch>(switches.at(1)).value, isTrue);

        await tester.tap(switches.at(0));
        await tester.pumpAndSettle();
        expect(tester.widget<Switch>(switches.at(0)).value, isFalse);
        expect(
          capturedNotifications.any(
            (n) => n.message == 'Listening activity is now hidden',
          ),
          isTrue,
        );

        await tester.tap(switches.at(1));
        await tester.pumpAndSettle();
        expect(tester.widget<Switch>(switches.at(1)).value, isFalse);
        expect(
          capturedNotifications.any(
            (n) => n.message == 'Online status is now hidden',
          ),
          isTrue,
        );

        // Back navigation returns to SettingsScreen
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Change Password fields are obscured by default and toggle visibility independently',
      (tester) async {
        await tester.pumpWidget(buildTestApp(home: const ChangePasswordScreen()));
        await tester.pumpAndSettle();

        final editableTexts = tester
            .widgetList<EditableText>(find.byType(EditableText))
            .toList();
        expect(editableTexts, hasLength(3));
        expect(editableTexts[0].obscureText, isTrue);
        expect(editableTexts[1].obscureText, isTrue);
        expect(editableTexts[2].obscureText, isTrue);

        final showButtons = find.byTooltip('Show password');
        expect(showButtons, findsNWidgets(3));

        // Toggle only the second field
        await tester.tap(showButtons.at(1));
        await tester.pump();

        final updatedEditableTexts = tester
            .widgetList<EditableText>(find.byType(EditableText))
            .toList();
        expect(updatedEditableTexts[0].obscureText, isTrue);
        expect(updatedEditableTexts[1].obscureText, isFalse);
        expect(updatedEditableTexts[2].obscureText, isTrue);
      },
    );

    testWidgets(
      'Change Password validates empty fields, password strength, and mismatched confirmation',
      (tester) async {
        await tester.pumpWidget(buildTestApp(home: const ChangePasswordScreen()));
        await tester.pumpAndSettle();

        final fields = find.byType(TextFormField);

        // Submit empty form
        await tester.tap(find.text('Update Password'));
        await tester.pumpAndSettle();

        expect(find.text('Current password is required'), findsOneWidget);
        expect(find.text('New password is required'), findsOneWidget);
        expect(find.text('Please confirm your new password'), findsOneWidget);
        expect(
          capturedNotifications.last.type,
          NotificationType.error,
        );

        // Weak password (no number, too short) + mismatched confirm
        await tester.enterText(fields.at(0), 'OldPass123');
        await tester.enterText(fields.at(1), 'short');
        await tester.enterText(fields.at(2), 'different');
        await tester.pump();

        await tester.tap(find.text('Update Password'));
        await tester.pumpAndSettle();

        expect(
          find.text('Password must be at least 8 characters'),
          findsOneWidget,
        );
        expect(find.text('Passwords do not match'), findsOneWidget);

        // Valid length & letter, missing number, mismatched confirm
        await tester.enterText(fields.at(1), 'abcdefgh');
        await tester.enterText(fields.at(2), 'abcdefgh1');
        await tester.pump();

        await tester.tap(find.text('Update Password'));
        await tester.pumpAndSettle();

        expect(find.text('Password must include a number'), findsOneWidget);
        expect(find.text('Passwords do not match'), findsOneWidget);
      },
    );

    testWidgets(
      'Change Password simulated submission shows loading, navigates to PasswordUpdatedScreen, and returns to Settings',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Settings -> Change Password
        await tester.tap(find.text('Change Password'));
        await tester.pumpAndSettle();
        expect(find.byType(ChangePasswordScreen), findsOneWidget);

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Current123');
        await tester.enterText(fields.at(1), 'NewPass123');
        await tester.enterText(fields.at(2), 'NewPass123');
        await tester.pump();

        await tester.tap(find.text('Update Password'));
        await tester.pump();

        // Loading feedback active while simulated delay runs
        final button = tester.widget<GradientButton>(
          find.byType(GradientButton),
        );
        expect(button.isLoading, isTrue);

        await tester.pump(const Duration(milliseconds: 850));
        await tester.pumpAndSettle();

        expect(
          capturedNotifications.any(
            (n) =>
                n.type == NotificationType.success &&
                n.message == 'Password updated successfully.',
          ),
          isTrue,
        );
        expect(find.byType(PasswordUpdatedScreen), findsOneWidget);
        expect(find.text('Password Updated!'), findsOneWidget);
        expect(
          find.text('Your password has been changed successfully.'),
          findsOneWidget,
        );
        expect(find.text('Back to Settings'), findsOneWidget);

        // Back to Settings returns to SettingsScreen
        await tester.tap(find.text('Back to Settings'));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);
      },
    );

    testWidgets(
      'All Account Settings screens render without layout overflow on small devices (320x568)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final screen in const <Widget>[
          SettingsScreen(),
          PrivacySettingsScreen(),
          ChangePasswordScreen(),
          PasswordUpdatedScreen(),
        ]) {
          await tester.pumpWidget(buildTestApp(home: screen));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Expected no overflow on ${screen.runtimeType}',
          );
        }
      },
    );
  });
}
