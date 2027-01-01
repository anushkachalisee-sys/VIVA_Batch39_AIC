import 'package:url_launcher/url_launcher.dart';

/// Reasons why an external URL validation or launch attempt can fail.
enum ExternalUrlFailureReason {
  empty,
  malformed,
  invalidScheme,
  missingHost,
  placeholder,
  cannotLaunch,
  launchFailed,
}

/// Result of validating an external HTTP/HTTPS URL.
class ExternalUrlValidationResult {
  final bool isValid;
  final Uri? uri;
  final ExternalUrlFailureReason? failureReason;
  final String? errorMessage;

  const ExternalUrlValidationResult._({
    required this.isValid,
    this.uri,
    this.failureReason,
    this.errorMessage,
  });

  const ExternalUrlValidationResult.valid(Uri uri)
      : this._(isValid: true, uri: uri);

  const ExternalUrlValidationResult.invalid({
    required ExternalUrlFailureReason reason,
    required String message,
  }) : this._(
          isValid: false,
          failureReason: reason,
          errorMessage: message,
        );
}

/// Result of attempting to launch an external URL.
class ExternalUrlLaunchResult {
  final bool isSuccess;
  final Uri? launchedUri;
  final ExternalUrlFailureReason? failureReason;
  final String? errorMessage;

  const ExternalUrlLaunchResult._({
    required this.isSuccess,
    this.launchedUri,
    this.failureReason,
    this.errorMessage,
  });

  const ExternalUrlLaunchResult.success(Uri uri)
      : this._(isSuccess: true, launchedUri: uri);

  const ExternalUrlLaunchResult.failure({
    required ExternalUrlFailureReason reason,
    required String message,
  }) : this._(
          isSuccess: false,
          failureReason: reason,
          errorMessage: message,
        );
}

/// Abstraction for validating and launching external HTTP/HTTPS URLs.
abstract class ExternalUrlService {
  /// Validates [rawUrl] as an HTTP/HTTPS URL with a non-empty host.
  ExternalUrlValidationResult validateHttpUrl(String? rawUrl);

  /// Returns `true` when [rawUrl] is a valid launchable HTTP/HTTPS URL.
  bool isValidHttpUrl(String? rawUrl);

  /// Validates [rawUrl], checks launchability, and opens it externally.
  Future<ExternalUrlLaunchResult> launchExternalUrl(String? rawUrl);
}

typedef CanLaunchUrlFn = Future<bool> Function(Uri uri);
typedef LaunchUrlFn = Future<bool> Function(Uri uri, {LaunchMode mode});

/// `url_launcher`-backed implementation of [ExternalUrlService].
class UrlLauncherExternalUrlService implements ExternalUrlService {
  static const String _legacyTicketPlaceholder =
      'https://viva.music/tickets/checkout';

  final CanLaunchUrlFn _canLaunchUrl;
  final LaunchUrlFn _launchUrl;

  UrlLauncherExternalUrlService({
    CanLaunchUrlFn? canLaunchUrlFn,
    LaunchUrlFn? launchUrlFn,
  })  : _canLaunchUrl = canLaunchUrlFn ?? canLaunchUrl,
        _launchUrl = launchUrlFn ?? launchUrl;

  /// Returns `true` if [rawUrl] matches the legacy placeholder ticket URL.
  static bool isPlaceholderTicketUrl(String? rawUrl) {
    if (rawUrl == null) return false;
    final normalized = rawUrl.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return normalized == _legacyTicketPlaceholder ||
        normalized == '$_legacyTicketPlaceholder/';
  }

  @override
  ExternalUrlValidationResult validateHttpUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) {
      return const ExternalUrlValidationResult.invalid(
        reason: ExternalUrlFailureReason.empty,
        message: 'Ticket link is not available.',
      );
    }

    if (isPlaceholderTicketUrl(trimmed)) {
      return const ExternalUrlValidationResult.invalid(
        reason: ExternalUrlFailureReason.placeholder,
        message: 'Official ticket link is not available for this event.',
      );
    }

    if (trimmed.contains(RegExp(r'\s'))) {
      return const ExternalUrlValidationResult.invalid(
        reason: ExternalUrlFailureReason.malformed,
        message: 'Invalid URL format.',
      );
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null) {
      return const ExternalUrlValidationResult.invalid(
        reason: ExternalUrlFailureReason.malformed,
        message: 'Invalid URL format.',
      );
    }

    final scheme = uri.scheme.toLowerCase();
    if (scheme.isEmpty) {
      return const ExternalUrlValidationResult.invalid(
        reason: ExternalUrlFailureReason.malformed,
        message: 'URL must include http:// or https://.',
      );
    }

    if (scheme != 'http' && scheme != 'https') {
      return const ExternalUrlValidationResult.invalid(
        reason: ExternalUrlFailureReason.invalidScheme,
        message: 'Only HTTP and HTTPS links are supported.',
      );
    }

    if (!uri.hasAuthority || uri.host.trim().isEmpty) {
      return const ExternalUrlValidationResult.invalid(
        reason: ExternalUrlFailureReason.missingHost,
        message: 'URL is missing a valid host.',
      );
    }

    return ExternalUrlValidationResult.valid(uri);
  }

  @override
  bool isValidHttpUrl(String? rawUrl) => validateHttpUrl(rawUrl).isValid;

  @override
  Future<ExternalUrlLaunchResult> launchExternalUrl(String? rawUrl) async {
    final validation = validateHttpUrl(rawUrl);
    if (!validation.isValid || validation.uri == null) {
      return ExternalUrlLaunchResult.failure(
        reason: validation.failureReason ?? ExternalUrlFailureReason.malformed,
        message: validation.errorMessage ?? 'Invalid URL.',
      );
    }

    final uri = validation.uri!;
    try {
      final supported = await _canLaunchUrl(uri);
      if (!supported) {
        return const ExternalUrlLaunchResult.failure(
          reason: ExternalUrlFailureReason.cannotLaunch,
          message: 'No application is available to open this link.',
        );
      }

      final launched = await _launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        return const ExternalUrlLaunchResult.failure(
          reason: ExternalUrlFailureReason.launchFailed,
          message: 'Could not open the external link.',
        );
      }

      return ExternalUrlLaunchResult.success(uri);
    } catch (_) {
      return const ExternalUrlLaunchResult.failure(
        reason: ExternalUrlFailureReason.launchFailed,
        message: 'Failed to open the external link. Please try again.',
      );
    }
  }
}
