import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../shared/enums/auth_role.dart';
import '../providers/auth_provider.dart';
import 'widgets/password_recovery_header.dart';
import 'widgets/password_recovery_illustration.dart';

/// Screen 1: Forgot Password Screen
class ForgotPasswordScreen extends StatefulWidget {
  final AuthRole role;

  const ForgotPasswordScreen({super.key, this.role = AuthRole.listener});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// Resolves the effective [AuthRole], checking constructor or route arguments.
  AuthRole _getEffectiveRole() {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is AuthRole) {
      return routeArgs;
    }
    return widget.role;
  }

  /// Handles form validation and sends password reset via [AuthProvider].
  Future<void> _handleSendResetLink() async {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState?.validate() ?? false) {
      final authProvider = context.read<AuthProvider>();
      final role = _getEffectiveRole();
      final email = _emailController.text.trim();

      final success = await authProvider.sendPasswordReset(email: email);

      if (!mounted) return;

      if (success) {
        Navigator.pushNamed(
          context,
          AppRoutes.checkYourInbox,
          arguments: {'role': role, 'email': email, 'isPasswordReset': true},
        );
      } else {
        if (authProvider.errorMessage != null) {
          _showErrorSnackBar(authProvider.errorMessage!);
        }
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.errorText),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.secondaryBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.errorText, width: 1.2),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Returns to the originating login screen.
  void _handleBackToLogin() {
    final role = _getEffectiveRole();
    final targetRoute = role == AuthRole.artist
        ? AppRoutes.artistLogin
        : AppRoutes.userLogin;

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(targetRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar with Back Arrow and Centered VIVA Logo
                PasswordRecoveryHeader(onBack: _handleBackToLogin),

                const SizedBox(height: 28),

                // Cosmic Envelope & Lock Illustration
                const PasswordRecoveryIllustration(
                  type: RecoveryIllustrationType.lock,
                ),

                const SizedBox(height: 28),

                // Screen Heading
                const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 8),

                // Description Text
                const Text(
                  'No worries! Enter your email address and we\'ll help you reset your password.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 28),

                // Email Input Label & Text Field
                const Text(
                  'Email Address',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  hintText: 'Enter your email address',
                  controller: _emailController,
                  prefixIcon: const Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.secondaryText,
                    size: 20,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleSendResetLink(),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email address';
                    }
                    final emailRegex = RegExp(
                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                    );
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // "Send Reset Link" Gradient Action Button
                GradientButton(
                  text: 'Send Reset Link',
                  borderRadius: BorderRadius.circular(16),
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.primaryText,
                  ),
                  isLoading: authProvider.isLoading,
                  onPressed: _handleSendResetLink,
                ),

                const SizedBox(height: 36),

                // Footer: "Remember your password? Back to Login"
                Center(
                  child: Column(
                    children: [
                      const Text(
                        'Remember your password?',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _handleBackToLogin,
                        child: const Text(
                          'Back to Login',
                          style: TextStyle(
                            color: AppColors.accentCyan,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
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
      ),
    );
  }
}
