import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/errors/error_message_mapper.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/core/utils/app_notifications.dart';

void main() {
  tearDown(() {
    AppNotifications.resetForTesting();
  });

  group('ErrorMessageMapper', () {
    test('maps network exceptions and unavailable codes cleanly', () {
      expect(
        ErrorMessageMapper.map(const SocketException('Failed host lookup')),
        'Network connection failed. Please check your internet and try again.',
      );
      expect(
        ErrorMessageMapper.map(TimeoutException('Timed out')),
        'The request timed out. Please check your connection and try again.',
      );
      expect(
        ErrorMessageMapper.map(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ),
        'Network connection failed. Please check your internet and try again.',
      );
    });

    test('maps FirebaseAuth credential, email, and password errors cleanly', () {
      expect(
        ErrorMessageMapper.map(
          FirebaseAuthException(code: 'invalid-email'),
        ),
        'Please enter a valid email address.',
      );
      expect(
        ErrorMessageMapper.map(
          FirebaseAuthException(code: 'wrong-password'),
        ),
        'Invalid email or password. Please check your credentials and try again.',
      );
      expect(
        ErrorMessageMapper.map(
          FirebaseAuthException(code: 'invalid-credential'),
        ),
        'Invalid email or password. Please check your credentials and try again.',
      );
      expect(
        ErrorMessageMapper.map(
          FirebaseAuthException(code: 'email-already-in-use'),
        ),
        'An account with this email address already exists.',
      );
      expect(
        ErrorMessageMapper.map(
          FirebaseAuthException(code: 'weak-password'),
        ),
        'Password is too weak. Please use a stronger password.',
      );
    });

    test('maps permission, Firestore, and image upload failures cleanly', () {
      expect(
        ErrorMessageMapper.map(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
            message: 'Missing or insufficient permissions for uid: secret_123',
          ),
        ),
        'You do not have permission to perform this action.',
      );
      expect(
        ErrorMessageMapper.map(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'aborted',
            message: 'Internal firestore transaction aborted',
          ),
        ),
        'Unable to save or load data right now. Please try again.',
      );
      expect(
        ErrorMessageMapper.map(
          FirebaseException(
            plugin: 'firebase_storage',
            code: 'storage/retry-limit-exceeded',
          ),
        ),
        'Failed to upload image. Please check your connection and try again.',
      );
      expect(
        ErrorMessageMapper.map(
          const ServerFailure('Upload canceled', code: 'storage/canceled'),
        ),
        'Image upload was canceled.',
      );
    });

    test('sanitizes raw technical errors and never leaks sensitive details', () {
      final result = ErrorMessageMapper.map(
        const AuthFailure(
          'User profile document not found in Firestore for UID: secret_uid_999',
          code: 'user-profile-not-found',
        ),
      );
      expect(result, isNot(contains('secret_uid_999')));
      expect(result, 'Your account profile could not be loaded. Please try again.');

      final leaked = ErrorMessageMapper.map(
        Exception('[firebase_auth/unknown] password: mySecretPassword123'),
      );
      expect(leaked, isNot(contains('mySecretPassword123')));
      expect(leaked, ErrorMessageMapper.defaultErrorMessage);
    });
  });

  group('AppNotifications', () {
    test('dispatches styled notifications for success, error, warning, info', () async {
      final dispatched = <({NotificationType type, String msg, Object bg})>[];
      AppNotifications.testDispatcher = ({
        required message,
        required type,
        required backgroundColor,
        required textColor,
        required webBgColor,
        required toastLength,
        required timeInSecForIosWeb,
      }) async {
        dispatched.add((type: type, msg: message, bg: backgroundColor));
      };

      await AppNotifications.showSuccess('Preferences saved!');
      await AppNotifications.showError(
        FirebaseAuthException(code: 'weak-password'),
      );
      await AppNotifications.showWarning('Please accept terms.');
      await AppNotifications.showInfo('Verification link sent.');

      expect(dispatched, hasLength(4));
      expect(dispatched[0].type, NotificationType.success);
      expect(dispatched[0].bg, AppColors.success);
      expect(dispatched[1].type, NotificationType.error);
      expect(dispatched[1].bg, AppColors.error);
      expect(
        dispatched[1].msg,
        'Password is too weak. Please use a stronger password.',
      );
      expect(dispatched[2].type, NotificationType.warning);
      expect(dispatched[2].bg, AppColors.warning);
      expect(dispatched[3].type, NotificationType.info);
      expect(dispatched[3].bg, AppColors.info);
    });

    test('suppresses duplicate error notifications within dedupe window', () async {
      var now = DateTime.utc(2026, 12, 10, 10, 0, 0);
      AppNotifications.clock = () => now;

      final messages = <String>[];
      AppNotifications.testDispatcher = ({
        required message,
        required type,
        required backgroundColor,
        required textColor,
        required webBgColor,
        required toastLength,
        required timeInSecForIosWeb,
      }) async {
        messages.add(message);
      };

      await AppNotifications.showError(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      now = now.add(const Duration(milliseconds: 500));
      await AppNotifications.showError(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      expect(messages, hasLength(1));

      // After dedupe window expires, same error can be shown again
      now = now.add(const Duration(seconds: 3));
      await AppNotifications.showError(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      expect(messages, hasLength(2));
    });
  });
}
