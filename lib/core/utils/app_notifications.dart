import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../constants/colors.dart';
import '../errors/error_message_mapper.dart';

/// Semantic notification categories supported across VIVA.
enum NotificationType {
  success,
  error,
  warning,
  info,
}

/// Signature for dispatching a toast notification (overridable in tests).
typedef ToastDispatcher = Future<void> Function({
  required String message,
  required NotificationType type,
  required Color backgroundColor,
  required Color textColor,
  required String webBgColor,
  required Toast toastLength,
  required int timeInSecForIosWeb,
});

/// Centralized Fluttertoast-based notification utility for VIVA.
///
/// Provides consistent styling for success, error, warning, and info messages,
/// automatic error sanitization via [ErrorMessageMapper], and short-window
/// deduplication to prevent duplicate notifications for the same error.
abstract final class AppNotifications {
  static const Duration defaultDedupeWindow = Duration(seconds: 2);

  static String? _lastMessage;
  static NotificationType? _lastType;
  static DateTime? _lastShownAt;

  @visibleForTesting
  static ToastDispatcher? testDispatcher;

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Displays a success toast notification.
  static Future<void> showSuccess(String message) {
    return show(message, type: NotificationType.success);
  }

  /// Maps [error] to a user-friendly message and displays an error toast.
  static Future<void> showError(
    Object error, {
    String fallbackMessage = ErrorMessageMapper.defaultErrorMessage,
  }) {
    final friendlyMessage = ErrorMessageMapper.map(
      error,
      fallbackMessage: fallbackMessage,
    );
    return show(friendlyMessage, type: NotificationType.error);
  }

  /// Displays a warning toast notification.
  static Future<void> showWarning(String message) {
    return show(message, type: NotificationType.warning);
  }

  /// Displays an informational toast notification.
  static Future<void> showInfo(String message) {
    return show(message, type: NotificationType.info);
  }

  /// Displays a styled toast notification of [type], suppressing duplicate
  /// notifications emitted within [dedupeWindow].
  static Future<void> show(
    String message, {
    required NotificationType type,
    Duration dedupeWindow = defaultDedupeWindow,
  }) async {
    final normalized = message.trim();
    if (normalized.isEmpty) {
      return;
    }

    final now = clock();
    if (_isDuplicate(normalized, type, now, dedupeWindow)) {
      return;
    }

    _lastMessage = normalized;
    _lastType = type;
    _lastShownAt = now;

    final style = _styleFor(type);

    if (testDispatcher != null) {
      await testDispatcher!(
        message: normalized,
        type: type,
        backgroundColor: style.backgroundColor,
        textColor: AppColors.primaryText,
        webBgColor: style.webBgColor,
        toastLength: style.toastLength,
        timeInSecForIosWeb: style.durationSeconds,
      );
      return;
    }

    unawaited(_dispatchPlatformToast(normalized, style));
  }

  static Future<void> _dispatchPlatformToast(
    String message,
    _NotificationStyle style,
  ) async {
    try {
      await Fluttertoast.cancel();
      await Fluttertoast.showToast(
        msg: message,
        toastLength: style.toastLength,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: style.durationSeconds,
        backgroundColor: style.backgroundColor,
        textColor: AppColors.primaryText,
        fontSize: 14.0,
        webBgColor: style.webBgColor,
        webPosition: 'center',
      );
    } on MissingPluginException {
      // Safe no-op in headless widget/unit tests without native toast channels.
    } on PlatformException {
      // Prevent toast platform errors from breaking app flow.
    } catch (_) {
      // Never let platform toast failures propagate unhandled from an unawaited future.
    }
  }

  /// Clears deduplication state and test overrides (for unit/widget tests).
  @visibleForTesting
  static void resetForTesting() {
    _lastMessage = null;
    _lastType = null;
    _lastShownAt = null;
    testDispatcher = null;
    clock = DateTime.now;
  }

  static bool _isDuplicate(
    String message,
    NotificationType type,
    DateTime now,
    Duration window,
  ) {
    if (_lastMessage != message || _lastType != type || _lastShownAt == null) {
      return false;
    }
    return now.difference(_lastShownAt!) < window;
  }

  static _NotificationStyle _styleFor(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return const _NotificationStyle(
          backgroundColor: AppColors.success,
          webBgColor: '#10B981',
          toastLength: Toast.LENGTH_SHORT,
          durationSeconds: 3,
        );
      case NotificationType.error:
        return const _NotificationStyle(
          backgroundColor: AppColors.error,
          webBgColor: '#EF4444',
          toastLength: Toast.LENGTH_LONG,
          durationSeconds: 4,
        );
      case NotificationType.warning:
        return const _NotificationStyle(
          backgroundColor: AppColors.warning,
          webBgColor: '#F59E0B',
          toastLength: Toast.LENGTH_SHORT,
          durationSeconds: 3,
        );
      case NotificationType.info:
        return const _NotificationStyle(
          backgroundColor: AppColors.info,
          webBgColor: '#3B82F6',
          toastLength: Toast.LENGTH_SHORT,
          durationSeconds: 3,
        );
    }
  }
}

class _NotificationStyle {
  final Color backgroundColor;
  final String webBgColor;
  final Toast toastLength;
  final int durationSeconds;

  const _NotificationStyle({
    required this.backgroundColor,
    required this.webBgColor,
    required this.toastLength,
    required this.durationSeconds,
  });
}
