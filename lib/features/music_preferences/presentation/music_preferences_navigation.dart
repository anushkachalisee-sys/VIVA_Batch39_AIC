import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/errors/failures.dart';
import '../../authentication/presentation/providers/auth_provider.dart';
import '../../listener_profile/domain/repositories/listener_profile_repository.dart';
import '../domain/repositories/music_preference_repository.dart';

/// Safely reads an optional provider of type [T] without throwing if absent.
T? readOptionalProvider<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Resolves where a verified listener should navigate next in the onboarding
/// flow: US04 Listener Profile Setup -> US05 Music Preferences -> Listener Home.
///
/// 1. When [listenerProfileRepository] is provided, fetches the latest listener
///    profile from Firestore and returns [AppRoutes.editProfile] if the profile
///    is missing or `hasCompletedListenerProfile` is `false`.
/// 2. Fetches saved preferences from [musicPreferenceRepository] and returns
///    [AppRoutes.musicPreferences] if no preferences exist yet.
/// 3. Syncs `isProfileComplete` to `true` when saved preferences exist and
///    returns [completedRoute].
///
/// Repository errors propagate so failures are never silently treated as
/// missing profiles or preferences.
Future<String> resolveListenerPostAuthRoute({
  required AuthProvider authProvider,
  required MusicPreferenceRepository musicPreferenceRepository,
  ListenerProfileRepository? listenerProfileRepository,
  String completedRoute = AppRoutes.discover,
}) async {
  final currentUser = authProvider.currentUser;
  final uid = (currentUser != null && currentUser.uid.trim().isNotEmpty)
      ? currentUser.uid.trim()
      : (listenerProfileRepository?.getCurrentUserId()?.trim() ??
            musicPreferenceRepository.getCurrentUserId()?.trim());

  if (uid == null || uid.isEmpty) {
    if (listenerProfileRepository != null) {
      throw const AuthFailure(
        'Please sign in to continue.',
        code: 'unauthenticated',
      );
    }
    return AppRoutes.musicPreferences;
  }

  if (listenerProfileRepository != null) {
    final latestProfile = await listenerProfileRepository.getListenerProfile();
    if (latestProfile == null || !latestProfile.hasCompletedListenerProfile) {
      return AppRoutes.editProfile;
    }
  }

  final existingPreferences =
      await musicPreferenceRepository.getMusicPreferencesByUserId(uid);

  if (existingPreferences == null) {
    return AppRoutes.musicPreferences;
  }

  if (currentUser != null && !currentUser.isProfileComplete) {
    await authProvider.updateUserProfile(isProfileComplete: true);
  }

  return completedRoute;
}

/// Resolves the next required listener onboarding step and navigates via
/// `pushNamedAndRemoveUntil`, clearing the authentication/onboarding stack.
Future<void> navigateToListenerNextOnboardingStep({
  required BuildContext context,
  required AuthProvider authProvider,
  required MusicPreferenceRepository musicPreferenceRepository,
  required ListenerProfileRepository listenerProfileRepository,
  String completedRoute = AppRoutes.discover,
}) async {
  final targetRoute = await resolveListenerPostAuthRoute(
    authProvider: authProvider,
    musicPreferenceRepository: musicPreferenceRepository,
    listenerProfileRepository: listenerProfileRepository,
    completedRoute: completedRoute,
  );

  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil(
    targetRoute,
    (route) => false,
    arguments: targetRoute == AppRoutes.editProfile
        ? const <String, dynamic>{'isOnboarding': true}
        : null,
  );
}
