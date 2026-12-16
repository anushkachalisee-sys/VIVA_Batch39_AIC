import 'dart:typed_data';

import '../../../../core/errors/failures.dart';

/// Validated avatar binary payload and resolved image metadata.
class ValidatedAvatarImage {
  final Uint8List bytes;
  final String extension;
  final String contentType;

  const ValidatedAvatarImage({
    required this.bytes,
    required this.extension,
    required this.contentType,
  });
}

/// Pure domain validation helpers for US04 listener profile fields and avatars.
abstract final class ListenerProfileValidator {
  static const int maxDisplayNameLength = 60;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;
  static const int maxBioLength = 150;
  static const int maxLocationLength = 100;

  /// Maximum permitted avatar file size (5 MB).
  static const int maxAvatarSizeBytes = 5 * 1024 * 1024;

  static const Set<String> supportedAvatarExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9._]+$');

  /// Validates and normalizes a listener display name.
  static String validateDisplayName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure(
        'Display name cannot be empty.',
        code: 'invalid-display-name',
      );
    }
    if (trimmed.length > maxDisplayNameLength) {
      throw const ValidationFailure(
        'Display name cannot exceed $maxDisplayNameLength characters.',
        code: 'invalid-display-name',
      );
    }
    return trimmed;
  }

  /// Validates and normalizes a listener username (strips leading `@`).
  static String validateUsername(String value) {
    var normalized = value.trim();
    if (normalized.startsWith('@')) {
      normalized = normalized.substring(1).trim();
    }
    if (normalized.isEmpty) {
      throw const ValidationFailure(
        'Username cannot be empty.',
        code: 'invalid-username',
      );
    }
    if (normalized.length < minUsernameLength ||
        normalized.length > maxUsernameLength) {
      throw const ValidationFailure(
        'Username must be between $minUsernameLength and $maxUsernameLength characters.',
        code: 'invalid-username',
      );
    }
    if (!_usernamePattern.hasMatch(normalized)) {
      throw const ValidationFailure(
        'Username can only contain letters, numbers, periods, and underscores.',
        code: 'invalid-username',
      );
    }
    return normalized;
  }

  /// Validates and normalizes an optional listener bio.
  ///
  /// Returns `null` when [value] is `null` or whitespace-only so callers can
  /// explicitly clear the bio field on update.
  static String? validateBio(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxBioLength) {
      throw const ValidationFailure(
        'Bio cannot exceed $maxBioLength characters.',
        code: 'invalid-bio',
      );
    }
    return trimmed;
  }

  /// Validates and normalizes an optional listener location.
  ///
  /// Returns `null` when [value] is `null` or whitespace-only so callers can
  /// explicitly clear the location field on update.
  static String? validateLocation(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxLocationLength) {
      throw const ValidationFailure(
        'Location cannot exceed $maxLocationLength characters.',
        code: 'invalid-location',
      );
    }
    return trimmed;
  }

  /// Validates avatar image bytes, size, filename extension, and magic-byte signature.
  static ValidatedAvatarImage validateAvatar({
    required Uint8List bytes,
    required String fileName,
  }) {
    if (bytes.isEmpty) {
      throw const ValidationFailure(
        'Selected image file is empty or invalid.',
        code: 'invalid-image-file',
      );
    }

    final ext = _extractExtension(fileName);
    if (ext == null || !supportedAvatarExtensions.contains(ext)) {
      throw const ValidationFailure(
        'Invalid image format. Please choose a JPG, PNG, or WebP image.',
        code: 'invalid-image-format',
      );
    }

    if (bytes.length > maxAvatarSizeBytes) {
      throw const ValidationFailure(
        'Image size exceeds the 5 MB limit. Please choose a smaller image.',
        code: 'image-too-large',
      );
    }

    final detected = _detectImageFormat(bytes);
    if (detected == null) {
      throw const ValidationFailure(
        'Invalid or unsupported image file. Please choose a valid JPG, PNG, or WebP image.',
        code: 'invalid-image-format',
      );
    }

    return ValidatedAvatarImage(
      bytes: bytes,
      extension: detected.extension,
      contentType: detected.contentType,
    );
  }

  static String? _extractExtension(String fileName) {
    final trimmed = fileName.trim();
    final dotIndex = trimmed.lastIndexOf('.');
    if (dotIndex < 0 || dotIndex == trimmed.length - 1) {
      return null;
    }
    return trimmed.substring(dotIndex + 1).toLowerCase();
  }

  static _DetectedImageFormat? _detectImageFormat(Uint8List bytes) {
    // JPEG: FF D8 FF
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return const _DetectedImageFormat(
        extension: 'jpg',
        contentType: 'image/jpeg',
      );
    }

    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return const _DetectedImageFormat(
        extension: 'png',
        contentType: 'image/png',
      );
    }

    // WebP: RIFF....WEBP
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return const _DetectedImageFormat(
        extension: 'webp',
        contentType: 'image/webp',
      );
    }

    return null;
  }
}

class _DetectedImageFormat {
  final String extension;
  final String contentType;

  const _DetectedImageFormat({
    required this.extension,
    required this.contentType,
  });
}
