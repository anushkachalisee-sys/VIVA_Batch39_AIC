import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/utils/app_notifications.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../shared/enums/auth_role.dart';
import '../../../listener_profile/domain/repositories/listener_profile_repository.dart';
import '../../../music_preferences/domain/repositories/music_preference_repository.dart';
import '../../../music_preferences/presentation/music_preferences_navigation.dart';
import '../providers/auth_provider.dart';
import 'widgets/password_recovery_header.dart';
import 'widgets/password_recovery_illustration.dart';

/// Screen 2: Check Your Inbox & Email Verification Screen
///
/// Supports two distinct modes:
/// 1. Password Reset Mode (`isPasswordReset: true`): Shows password reset guidance and "Back to Login".
/// 2. Email Verification Mode (`isPasswordReset: false`): Shows verification actions ("I've Verified My Email", "Resend Verification Email").
class CheckYourInboxScreen extends StatefulWidget {
  final AuthRole role;
  final String? email;

  const CheckYourInboxScreen({
    super.key,
    this.role = AuthRole.listener,
    this.email,
  });

  @override
  State<CheckYourInboxScreen> createState() => _CheckYourInboxScreenState();
}

class _CheckYourInboxScreenState extends State<CheckYourInboxScreen> {
  bool _isCheckingVerification = false;
  bool _isResendingEmail = false;

  /// Resolves the effective [AuthRole] from constructor or route arguments.
  AuthRole _getEffectiveRole() {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is AuthRole) {
      return routeArgs;
    }
    if (routeArgs is Map && routeArgs['role'] is AuthRole) {
      return routeArgs['role'] as AuthRole;
    }
    return widget.role;
  }

  /// Resolves the effective email address from constructor or route arguments.
  String? _getEffectiveEmail() {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is Map && routeArgs['email'] is String) {
      return routeArgs['email'] as String;
    }
    return widget.email;
  }

  /// Determines whether the screen is in Password Reset mode.
  bool _isPasswordResetMode() {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is Map && routeArgs['isPasswordReset'] == true) {
      return true;
    }
    return false;
  }

  /// Navigates back to the originating login screen (Listener or Artist).
  void _navigateToLogin() {
    final effectiveRole = _getEffectiveRole();
    final targetRoute = effectiveRole == AuthRole.artist
        ? AppRoutes.artistLogin
        : AppRoutes.userLogin;

    Navigator.pushNamedAndRemoveUntil(context, targetRoute, (route) => false);
  }

  /// Checks email verification status via [AuthProvider].
  Future<void> _handleCheckVerification() async {
    if (_isCheckingVerification) return;

    setState(() {
      _isCheckingVerification = true;
    });

    final authProvider = context.read<AuthProvider>();

    if (authProvider.currentUser == null) {
      setState(() {
        _isCheckingVerification = false;
      });
      await AppNotifications.showWarning(
        'No active login session found. Please log in first to verify your account.',
      );
      return;
    }

    final isVerified = await authProvider.refreshEmailVerificationStatus();

    if (!mounted) return;

    if (isVerified) {
      final effectiveRole = authProvider.currentUser?.role;
      late final String targetRoute;

      if (effectiveRole == AuthRole.listener) {
        final musicPreferenceRepository =
            readOptionalProvider<MusicPreferenceRepository>(context) ??
            DependencyInjection.musicPreferenceRepository;
        final listenerProfileRepository =
            readOptionalProvider<ListenerProfileRepository>(context) ??
            DependencyInjection.listenerProfileRepository;
        try {
          targetRoute = await resolveListenerPostAuthRoute(
            authProvider: authProvider,
            musicPreferenceRepository: musicPreferenceRepository,
            listenerProfileRepository: listenerProfileRepository,
            completedRoute: AppRoutes.discover,
          );
        } catch (e) {
          if (!mounted) return;
          setState(() {
            _isCheckingVerification = false;
          });
          await AppNotifications.showError(e);
          return;
        }
      } else if (effectiveRole == AuthRole.artist) {
        targetRoute = AppRoutes.artistVerification;
      } else {
        setState(() {
          _isCheckingVerification = false;
        });
        await AppNotifications.showError(
          'Unable to determine account role. Please sign in again.',
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _isCheckingVerification = false;
      });
      await AppNotifications.showSuccess(
        'Email verified successfully! Welcome to VIVA.',
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        targetRoute,
        (route) => false,
        arguments: targetRoute == AppRoutes.editProfile
            ? const <String, dynamic>{'isOnboarding': true}
            : null,
      );
    } else {
      setState(() {
        _isCheckingVerification = false;
      });
      await AppNotifications.showInfo(
        'Email is not verified yet. Please check your inbox and click the verification link.',
      );
    }
  }

  /// Resends the email verification link.
  Future<void> _handleResendVerification() async {
    if (_isResendingEmail) return;

    setState(() {
      _isResendingEmail = true;
    });

    final authProvider = context.read<AuthProvider>();

    if (authProvider.currentUser == null) {
      setState(() {
        _isResendingEmail = false;
      });
      await AppNotifications.showWarning(
        'No active login session found. Please log in first to resend verification.',
      );
      return;
    }

    final sent = await authProvider.sendEmailVerification();

    if (!mounted) return;

    setState(() {
      _isResendingEmail = false;
    });

    if (sent) {
      await AppNotifications.showSuccess(
        'Verification email resent! Please check your inbox.',
      );
    } else {
      await AppNotifications.showError(
        authProvider.errorMessage ?? 'Failed to resend verification email.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPasswordReset = _isPasswordResetMode();
    final effectiveEmail = _getEffectiveEmail();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar with Back Arrow and Centered VIVA Logo
              PasswordRecoveryHeader(
                onBack: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    _navigateToLogin();
                  }
                },
              ),

              const SizedBox(height: 28),

              // Cosmic Envelope Illustration
              const PasswordRecoveryIllustration(
                type: RecoveryIllustrationType.successCheck,
              ),

              const SizedBox(height: 28),

              // Screen Heading
              const Text(
                'Check Your Inbox',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 12),

              // Description Text (Mode-Specific)
              Text(
                isPasswordReset
                    ? 'If an account matches ${effectiveEmail ?? "your email address"}, you\'ll receive a password reset link. Open the email and follow the link to choose a new password.'
                    : 'We\'ve sent a verification email to ${effectiveEmail ?? "your registered address"}. Open the email and follow the link to verify your account.',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 28),

              // Mode 1: Email Verification Mode Actions
              if (!isPasswordReset) ...[
                GradientButton(
                  text: 'I\'ve Verified My Email',
                  borderRadius: BorderRadius.circular(16),
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: AppColors.primaryText,
                  ),
                  isLoading: _isCheckingVerification,
                  onPressed: _handleCheckVerification,
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton.icon(
                    onPressed: _isResendingEmail
                        ? null
                        : _handleResendVerification,
                    icon: _isResendingEmail
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accentCyan,
                            ),
                          )
                        : const Icon(
                            Icons.mark_email_read_rounded,
                            size: 16,
                            color: AppColors.accentCyan,
                          ),
                    label: const Text(
                      'Resend Verification Email',
                      style: TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Mode 2 & Common Action: Back to Login Button
              GradientButton(
                text: 'Back to Login',
                borderRadius: BorderRadius.circular(16),
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.primaryText,
                ),
                onPressed: _navigateToLogin,
              ),

              const SizedBox(height: 40),

              // Footer: Spam/Junk folder guidance
              Center(
                child: Column(
                  children: const [
                    Text(
                      'Can\'t find the email?',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Check your spam or junk folder.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'It may take a few minutes to arrive.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
