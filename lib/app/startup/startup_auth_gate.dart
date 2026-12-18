import 'dart:async';

import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/di/dependency_injection.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/authentication/presentation/listener/user_login_page.dart';
import 'package:viva/features/authentication/presentation/password/check_your_inbox_screen.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/features/listener_profile/domain/repositories/listener_profile_repository.dart';
import 'package:viva/features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_navigation.dart';
import 'package:viva/shared/enums/auth_role.dart';

/// Resolves initial authentication restoration and post-auth routing once on
/// cold start without firing repeated navigations during rebuilds or login.
class StartupAuthGate extends StatefulWidget {
  const StartupAuthGate({super.key});

  @override
  State<StartupAuthGate> createState() => _StartupAuthGateState();
}

class _StartupAuthGateState extends State<StartupAuthGate> {
  AuthProvider? _authProvider;
  bool _hasResolvedInitialAuth = false;
  bool _isResolvingDestination = false;
  Widget? _resolvedChild;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextAuthProvider = readOptionalProvider<AuthProvider>(context);
    if (!identical(_authProvider, nextAuthProvider)) {
      _authProvider?.removeListener(_onAuthStateChanged);
      _authProvider = nextAuthProvider;
      _authProvider?.addListener(_onAuthStateChanged);
      _evaluateStartupAuth(fromBuildPhase: true);
    }
  }

  @override
  void dispose() {
    _authProvider?.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    if (!mounted) return;
    _evaluateStartupAuth(fromBuildPhase: false);
  }

  void _evaluateStartupAuth({required bool fromBuildPhase}) {
    if (_hasResolvedInitialAuth) return;

    final authProvider = _authProvider;
    if (authProvider == null) {
      _hasResolvedInitialAuth = true;
      _resolvedChild = const UserLoginPage();
      if (!fromBuildPhase && mounted) {
        setState(() {});
      }
      return;
    }

    switch (authProvider.status) {
      case AuthStatus.initializing:
      case AuthStatus.authenticating:
        return;

      case AuthStatus.unauthenticated:
      case AuthStatus.error:
        _hasResolvedInitialAuth = true;
        _authProvider?.removeListener(_onAuthStateChanged);
        _resolvedChild = const UserLoginPage();
        if (!fromBuildPhase && mounted) {
          setState(() {});
        }
        return;

      case AuthStatus.verificationPending:
        _hasResolvedInitialAuth = true;
        _authProvider?.removeListener(_onAuthStateChanged);
        final user = authProvider.currentUser;
        _resolvedChild = CheckYourInboxScreen(
          role: user?.role ?? AuthRole.listener,
          email: user?.email,
        );
        if (!fromBuildPhase && mounted) {
          setState(() {});
        }
        return;

      case AuthStatus.authenticated:
        _hasResolvedInitialAuth = true;
        _authProvider?.removeListener(_onAuthStateChanged);
        _isResolvingDestination = true;
        if (!fromBuildPhase && mounted) {
          setState(() {});
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _resolveAuthenticatedStartup();
        });
        return;
    }
  }

  Future<void> _resolveAuthenticatedStartup() async {
    if (!mounted) return;
    final authProvider = _authProvider;
    final currentUser = authProvider?.currentUser;

    if (authProvider == null || currentUser == null) {
      setState(() {
        _isResolvingDestination = false;
        _resolvedChild = const UserLoginPage();
      });
      return;
    }

    if (currentUser.role == AuthRole.artist) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.artistVerification,
        (route) => false,
      );
      return;
    }

    final musicPreferenceRepository =
        readOptionalProvider<MusicPreferenceRepository>(context) ??
        DependencyInjection.musicPreferenceRepository;
    final listenerProfileRepository =
        readOptionalProvider<ListenerProfileRepository>(context) ??
        DependencyInjection.listenerProfileRepository;

    try {
      await navigateToListenerNextOnboardingStep(
        context: context,
        authProvider: authProvider,
        musicPreferenceRepository: musicPreferenceRepository,
        listenerProfileRepository: listenerProfileRepository,
        completedRoute: AppRoutes.discover,
      );
    } catch (e) {
      if (!mounted) return;
      unawaited(AppNotifications.showError(e));
      setState(() {
        _isResolvingDestination = false;
        _resolvedChild = const UserLoginPage();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isResolvingDestination && _resolvedChild != null) {
      return _resolvedChild!;
    }

    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryPurple,
        ),
      ),
    );
  }
}
