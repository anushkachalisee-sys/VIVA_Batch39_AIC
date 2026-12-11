import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import 'failures.dart';

/// Maps technical exceptions, [Failure]s, and Firebase errors into clear,
/// user-friendly messages without exposing sensitive or internal details.
abstract final class ErrorMessageMapper {
  static const String defaultErrorMessage =
      'Something went wrong. Please try again.';

  static const String _networkMessage =
      'Network connection failed. Please check your internet and try again.';
  static const String _invalidCredentialsMessage =
      'Invalid email or password. Please check your credentials and try again.';
  static const String _permissionDeniedMessage =
      'You do not have permission to perform this action.';
  static const String _firestoreFailureMessage =
      'Unable to save or load data right now. Please try again.';
  static const String _imageUploadFailureMessage =
      'Failed to upload image. Please check your connection and try again.';

  /// Converts any [error] object into a sanitized, user-friendly message.
  static String map(
    Object error, {
    String fallbackMessage = defaultErrorMessage,
  }) {
    if (error is SocketException) {
      return _networkMessage;
    }
    if (error is TimeoutException) {
      return 'The request timed out. Please check your connection and try again.';
    }
    if (error is FormatException) {
      return 'Received unexpected data format. Please try again.';
    }

    if (error is FirebaseAuthException) {
      return _mapCode(error.code) ??
          'Authentication failed. Please check your details and try again.';
    }

    if (error is FirebaseException) {
      return _mapFirebaseException(error, fallbackMessage: fallbackMessage);
    }

    if (error is Failure) {
      final mappedByCode = _mapCode(error.code);
      if (mappedByCode != null) {
        return mappedByCode;
      }
      return _sanitizeMessage(error.message) ?? fallbackMessage;
    }

    if (error is String) {
      return _mapByMessagePattern(error) ??
          _sanitizeMessage(error) ??
          fallbackMessage;
    }

    final raw = error.toString();
    return _mapByMessagePattern(raw) ??
        _sanitizeMessage(raw) ??
        fallbackMessage;
  }

  static String _mapFirebaseException(
    FirebaseException error, {
    required String fallbackMessage,
  }) {
    final mappedByCode = _mapCode(error.code);
    if (mappedByCode != null) {
      return mappedByCode;
    }

    if (error.plugin == 'firebase_storage') {
      return _imageUploadFailureMessage;
    }
    if (error.plugin == 'cloud_firestore') {
      return _firestoreFailureMessage;
    }
    if (error.plugin == 'firebase_auth') {
      return 'Authentication failed. Please try again.';
    }

    return fallbackMessage;
  }

  static String? _mapCode(String? rawCode) {
    if (rawCode == null || rawCode.trim().isEmpty) {
      return null;
    }

    switch (rawCode.trim().toLowerCase()) {
      // Network & availability errors
      case 'network-request-failed':
      case 'unavailable':
      case 'network-error':
        return _networkMessage;
      case 'deadline-exceeded':
      case 'timeout':
        return 'The request timed out. Please try again.';

      // Auth credential & account errors
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'user-not-found':
      case 'invalid-login-credentials':
        return _invalidCredentialsMessage;
      case 'email-already-in-use':
        return 'An account with this email address already exists.';
      case 'weak-password':
        return 'Password is too weak. Please use a stronger password.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'unauthenticated':
      case 'requires-recent-login':
        return 'Please sign in again to continue.';
      case 'verification-email-delivery-failed':
        return 'Account created, but we could not send the verification email. Please try resending it.';
      case 'user-profile-not-found':
        return 'Your account profile could not be loaded. Please try again.';

      // Permission errors
      case 'permission-denied':
      case 'unauthorized':
      case 'storage/unauthorized':
      case 'storage/unauthenticated':
        return _permissionDeniedMessage;

      // Image / Storage upload errors
      case 'storage/canceled':
      case 'upload-canceled':
        return 'Image upload was canceled.';
      case 'storage/object-not-found':
        return 'The uploaded image could not be found. Please try again.';
      case 'storage/quota-exceeded':
      case 'storage/retry-limit-exceeded':
      case 'storage/unknown':
      case 'image-upload-failed':
      case 'upload-failed':
        return _imageUploadFailureMessage;

      // Firestore database errors
      case 'not-found':
        return 'The requested data could not be found.';
      case 'aborted':
      case 'already-exists':
      case 'data-loss':
      case 'failed-precondition':
      case 'internal':
      case 'resource-exhausted':
      case 'firestore-error':
        return _firestoreFailureMessage;

      default:
        return null;
    }
  }

  static String? _mapByMessagePattern(String raw) {
    final lower = raw.toLowerCase();

    if (lower.contains('network-request-failed') ||
        lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection refused') ||
        lower.contains('network connection failed') ||
        lower.contains('unable to reach the server')) {
      return _networkMessage;
    }
    if (lower.contains('timed out') || lower.contains('timeout')) {
      return 'The request timed out. Please try again.';
    }
    if (lower.contains('email-already-in-use') ||
        lower.contains('already exists with this email')) {
      return 'An account with this email address already exists.';
    }
    if (lower.contains('weak-password') ||
        lower.contains('password is too weak')) {
      return 'Password is too weak. Please use a stronger password.';
    }
    if (lower.contains('wrong-password') ||
        lower.contains('invalid-credential') ||
        lower.contains('user-not-found') ||
        lower.contains('incorrect password')) {
      return _invalidCredentialsMessage;
    }
    if (lower.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }
    if (lower.contains('permission-denied') ||
        lower.contains('insufficient permissions') ||
        lower.contains('only access or modify your own')) {
      return _permissionDeniedMessage;
    }
    if (lower.contains('image upload') ||
        lower.contains('firebase_storage') ||
        lower.contains('storage/')) {
      return _imageUploadFailureMessage;
    }
    if (lower.contains('cloud_firestore') ||
        lower.contains('firestore error') ||
        lower.contains('database connection error') ||
        lower.contains('failed to update profile')) {
      return _firestoreFailureMessage;
    }
    if (lower.contains('user profile document not found')) {
      return 'Your account profile could not be loaded. Please try again.';
    }
    return null;
  }

  static String? _sanitizeMessage(String raw) {
    var cleaned = raw.trim();
    const exceptionPrefix = 'Exception: ';
    if (cleaned.startsWith(exceptionPrefix)) {
      cleaned = cleaned.substring(exceptionPrefix.length).trim();
    }
    if (cleaned.isEmpty) {
      return null;
    }

    final lower = cleaned.toLowerCase();
    const sensitiveOrTechnicalMarkers = [
      '[firebase_',
      '[cloud_firestore',
      'firebaseexception',
      'firebaseauthexception',
      'platformexception',
      'stacktrace',
      'uid:',
      'password:',
      'credential',
      'bearer ',
      'http://',
      'https://',
      'package:',
      'dart:',
    ];

    for (final marker in sensitiveOrTechnicalMarkers) {
      if (lower.contains(marker)) {
        return null;
      }
    }

    if (cleaned.length > 160) {
      return null;
    }

    return cleaned;
  }
}
