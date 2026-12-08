import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/google_sign_in_button.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../shared/enums/auth_role.dart';
import '../providers/auth_provider.dart';
import 'password_requirements_widget.dart';
import 'terms_checkbox_widget.dart';
import 'viva_header.dart';

/// User/Listener Registration Screen for VIVA - Feel the Music.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Obscure password flags
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Terms agreement state
  bool _agreeToTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Triggered when tapping "Create Account"
  Future<void> _handleRegistration() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isPasswordRequirementsMet =
        PasswordRequirementsWidget.isPasswordValid(_passwordController.text);

    setState(() {
      _showTermsError = !_agreeToTerms;
    });

    if (isFormValid && isPasswordRequirementsMet && _agreeToTerms) {
      FocusScope.of(context).unfocus();

      final authProvider = context.read<AuthProvider>();
      final fullName = _fullNameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final success = await authProvider.register(
        email: email,
        password: password,
        displayName: fullName,
        role: AuthRole.listener,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.checkYourInbox,
          (route) => false,
          arguments: {'role': AuthRole.listener, 'email': email},
        );
      } else {
        if (authProvider.errorMessage != null) {
          _showErrorSnackBar(authProvider.errorMessage!);
        }
      }
    } else {
      _showErrorSnackBar(
        'Please fix the highlighted errors before proceeding.',
      );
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

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: Stack(
        children: [
          // Background Glow Accents
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.purpleAccent.withValues(alpha: 0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.pinkAccent.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main Responsive Scrollable Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const VivaHeader(),

                  const SizedBox(height: 28),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Full Name
                        CustomTextField(
                          labelText: 'Full Name',
                          hintText: 'Enter your full name',
                          controller: _fullNameController,
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.secondaryText,
                            size: 22,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Full name is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        // Username
                        CustomTextField(
                          labelText: 'Username',
                          hintText: 'Choose a username',
                          controller: _usernameController,
                          prefixIcon: const Text(
                            '@',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Username is required';
                            }
                            if (value.trim().length < 3) {
                              return 'Username must be at least 3 characters';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        // Email Address
                        CustomTextField(
                          labelText: 'Email Address',
                          hintText: 'Enter your email address',
                          controller: _emailController,
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: AppColors.secondaryText,
                            size: 22,
                          ),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email address is required';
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

                        const SizedBox(height: 18),

                        // Password
                        CustomTextField(
                          labelText: 'Password',
                          hintText: 'Create a password',
                          controller: _passwordController,
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.secondaryText,
                            size: 22,
                          ),
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.secondaryText,
                              size: 22,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password is required';
                            }
                            if (!PasswordRequirementsWidget.isPasswordValid(
                              value,
                            )) {
                              return 'Password must be at least 8 chars, with uppercase, number & special char';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        // Confirm Password
                        CustomTextField(
                          labelText: 'Confirm Password',
                          hintText: 'Re-enter your password',
                          controller: _confirmPasswordController,
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.secondaryText,
                            size: 22,
                          ),
                          obscureText: _obscureConfirmPassword,
                          textInputAction: TextInputAction.done,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.secondaryText,
                              size: 22,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please re-enter your password';
                            }
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 22),

                        // Terms Checkbox
                        TermsCheckboxWidget(
                          value: _agreeToTerms,
                          showError: _showTermsError,
                          onChanged: (newValue) {
                            setState(() {
                              _agreeToTerms = newValue ?? false;
                              if (_agreeToTerms) {
                                _showTermsError = false;
                              }
                            });
                          },
                        ),

                        const SizedBox(height: 26),

                        // Create Account Primary Button
                        GradientButton(
                          text: 'Create Account',
                          isLoading: authProvider.isLoading,
                          onPressed: _handleRegistration,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const GoogleSignInSection(),

                  const SizedBox(height: 28),

                  // Navigation Link: Already have an account? Log In
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.userLogin,
                          );
                        },
                        child: const Text(
                          'Log In',
                          style: TextStyle(
                            color: AppColors.cyanAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Navigation Link: Are you an artist? Register here
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.artistRegistration,
                        );
                      },
                      icon: const Icon(
                        Icons.mic_rounded,
                        size: 16,
                        color: AppColors.cyanAccent,
                      ),
                      label: const Text(
                        'Are you an artist? Register here',
                        style: TextStyle(
                          color: AppColors.cyanAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
