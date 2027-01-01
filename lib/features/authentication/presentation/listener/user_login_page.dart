import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../shared/enums/auth_role.dart';
import '../../../listener_profile/domain/repositories/listener_profile_repository.dart';
import '../../../music_preferences/domain/repositories/music_preference_repository.dart';
import '../../../music_preferences/presentation/music_preferences_navigation.dart';
import '../providers/auth_provider.dart';

/// Screen 1: VIVA User Login Screen
class UserLoginPage extends StatefulWidget {
  const UserLoginPage({super.key});

  @override
  State<UserLoginPage> createState() => _UserLoginPageState();
}

class _UserLoginPageState extends State<UserLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isCheckingOnboarding = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isCheckingOnboarding) return;
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final success = await authProvider.login(
        email: email,
        password: password,
        expectedRole: AuthRole.listener,
      );

      if (!mounted) return;

      if (success) {
        if (authProvider.isVerificationPending) {
          await AppNotifications.showInfo(
            'Please verify your email address to continue.',
          );
          if (!mounted) return;
          Navigator.pushNamed(
            context,
            AppRoutes.checkYourInbox,
            arguments: {'role': AuthRole.listener, 'email': email},
          );
        } else {
          final currentRole = authProvider.currentUser?.role;
          if (currentRole != AuthRole.listener) {
            await authProvider.signOut();
            if (!mounted) return;
            await AppNotifications.showError(
              currentRole == AuthRole.artist
                  ? 'This account is registered as an Artist. Please log in on the Artist login page.'
                  : 'Unable to verify listener account role. Please sign in again.',
            );
            return;
          }

          setState(() {
            _isCheckingOnboarding = true;
          });
          try {
            final musicPreferenceRepository =
                readOptionalProvider<MusicPreferenceRepository>(context) ??
                DependencyInjection.musicPreferenceRepository;
            final listenerProfileRepository =
                readOptionalProvider<ListenerProfileRepository>(context) ??
                DependencyInjection.listenerProfileRepository;
            final targetRoute = await resolveListenerPostAuthRoute(
              authProvider: authProvider,
              musicPreferenceRepository: musicPreferenceRepository,
              listenerProfileRepository: listenerProfileRepository,
              completedRoute: AppRoutes.discover,
            );
            if (!mounted) return;
            setState(() {
              _isCheckingOnboarding = false;
            });
            await AppNotifications.showSuccess('Welcome back to VIVA!');
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              targetRoute,
              (route) => false,
              arguments: targetRoute == AppRoutes.editProfile
                  ? const <String, dynamic>{'isOnboarding': true}
                  : null,
            );
          } catch (e) {
            if (!mounted) return;
            setState(() {
              _isCheckingOnboarding = false;
            });
            await AppNotifications.showError(e);
          }
        }
      } else {
        if (authProvider.errorMessage != null) {
          await AppNotifications.showError(authProvider.errorMessage!);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        height: screenHeight,
        decoration: const BoxDecoration(color: AppColors.background),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // Header Logo & Branding
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'VIVA',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Hero Soundwave Graphic Section
                  Center(
                    child: Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: AppColors.soundwaveGlow,
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryPurple.withValues(
                              alpha: 0.15,
                            ),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          AppAssets.soundwaveLogo,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.graphic_eq,
                                color: AppColors.primaryPink,
                                size: 64,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Welcome Section
                  const Text(
                    'Welcome Back!',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your next favorite song starts here.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Email Input Field
                  CustomTextField(
                    labelText: 'Email',
                    hintText: 'Enter your email',
                    controller: _emailController,
                    prefixIcon: const Icon(Icons.email_outlined),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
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

                  const SizedBox(height: 20),

                  // Password Input Field
                  CustomTextField(
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    controller: _passwordController,
                    prefixIcon: const Icon(Icons.lock_outline),
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  // Forgot Password Link
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.forgotPassword,
                          arguments: AuthRole.listener,
                        );
                      },
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: AppColors.accentCyan,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Log In Button
                  GradientButton(
                    text: 'Log In',
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    isLoading: authProvider.isLoading || _isCheckingOnboarding,
                    onPressed: _handleLogin,
                  ),

                  const SizedBox(height: 28),

                  // Horizontal Divider with "or continue with"
                  Row(
                    children: const [
                      Expanded(
                        child: Divider(color: AppColors.border, thickness: 1),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'or continue with',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: AppColors.border, thickness: 1),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Google Sign-In Button
                  OutlinedButton(
                    onPressed: () {
                      AppNotifications.showInfo(
                        'Google sign-in is coming soon.',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 54),
                      backgroundColor: AppColors.inputBackground,
                      side: const BorderSide(color: AppColors.border, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AppAssets.googleLogo,
                          height: 22,
                          width: 22,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.g_mobiledata_rounded,
                              color: AppColors.accentCyan,
                              size: 24,
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Continue with Google',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Explore Mood Discovery Button
                  GradientButton(
                    text: 'Explore Mood Discovery 😌',
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.moodSelection);
                    },
                  ),

                  const SizedBox(height: 32),

                  // Bottom Navigation Texts
                  Center(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'New to VIVA? ',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 14,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.registration,
                                );
                              },
                              child: const Text(
                                'Sign Up',
                                style: TextStyle(
                                  color: AppColors.accentCyan,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Here as an artist? ',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 14,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.artistLogin,
                                );
                              },
                              child: const Text(
                                'Artist Login',
                                style: TextStyle(
                                  color: AppColors.accentCyan,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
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
      ),
    );
  }
}
