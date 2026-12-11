import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../app/routes/app_routes.dart';
import '../../authentication/presentation/providers/auth_provider.dart';
import '../domain/repositories/music_preference_repository.dart';

/// Safely reads an optional provider of type [T] without throwing if absent.
T? readOptionalProvider<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Resolves where a verified listener should navigate after authentication.
///
/// Returns [AppRoutes.musicPreferences] when the user has no saved preferences
/// in Firestore yet, or [completedRoute] when preferences already exist.
/// Syncs `isProfileComplete` to `true` when saved preferences exist but the
/// user profile flag is still `false`.
Future<String> resolveListenerPostAuthRoute({
  required AuthProvider authProvider,
  required MusicPreferenceRepository musicPreferenceRepository,
  required String completedRoute,
}) async {
  final currentUser = authProvider.currentUser;
  final uid = (currentUser != null && currentUser.uid.trim().isNotEmpty)
      ? currentUser.uid.trim()
      : musicPreferenceRepository.getCurrentUserId()?.trim();

  if (uid == null || uid.isEmpty) {
    return AppRoutes.musicPreferences;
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
