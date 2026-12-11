import 'package:flutter/material.dart';
import '../../features/artist_profile/presentation/artist_verification_screen.dart';
import '../../features/artist_dashboard/presentation/create_post_screen.dart';
import '../../features/authentication/presentation/artist/artist_login_page.dart';
import '../../features/lyrics/presentation/lyrics_search_screen.dart';
import '../../features/mood/presentation/pages/mood_selection_page.dart';
import '../../features/music_discovery/presentation/pages/discover_screen.dart';
import '../../features/music_discovery/presentation/pages/discover_artists_screen.dart';
import '../../features/music_discovery/presentation/pages/following_artists_screen.dart';
import '../../features/music_discovery/presentation/pages/favourite_artists_screen.dart';
import '../../features/music_discovery/data/models/artist_item.dart';
import '../../features/artist_profile/presentation/artist_profile_screen.dart';
import '../../features/artist_profile/presentation/edit_artist_profile_screen.dart';
import '../../features/authentication/presentation/listener/user_login_page.dart';
import '../../features/authentication/presentation/password/check_your_inbox_screen.dart';
import '../../features/authentication/presentation/password/forgot_password_screen.dart';
import '../../features/artist_profile/presentation/artist_profile_setup_screen.dart';
import '../../features/artist_view_profile/presentation/screens/artist_view_profile_screen.dart';
import '../../features/profile/presentation/listener/pages/edit_profile_screen.dart';
import '../../features/community/presentation/pages/user_community_page.dart';
import '../../features/community/presentation/pages/artist_community_page.dart';
import '../../features/events/presentation/pages/events_discover_screen.dart';
import '../../features/events/presentation/pages/upcoming_events_screen.dart';
import '../../features/events/presentation/pages/event_detail_screen.dart';
import '../../features/events/data/models/event_model.dart';
import '../../features/events/presentation/providers/event_provider.dart';
import '../../shared/enums/auth_role.dart';
import '../../core/constants/app_assets.dart';

/// Navigation routes for VIVA.
class AppRoutes {
  static const String userLogin = '/user-login';
  static const String artistLogin = '/artist-login';
  static const String lyricsSearch = '/lyrics-search';
  static const String moodSelection = '/mood-selection';
  static const String discover = '/discover';
  static const String discoverArtists = '/discover-artists';
  static const String artistProfile = '/artist-profile';
  static const String followingArtists = '/following-artists';
  static const String favouriteArtists = '/favourite-artists';
  static const String editArtistProfile = '/edit-artist-profile';
  static const String forgotPassword = '/forgot-password';
  static const String checkYourInbox = '/check-your-inbox';
  static const String artistProfileSetup = '/artist-profile-setup';
  static const String artistViewProfile = '/artist-view-profile';
  static const String editProfile = '/edit-profile';
  static const String createPost = '/create-post';
  static const String artistVerification = '/artist-verification';
  static const String userCommunity = '/user-community';
  static const String artistCommunity = '/artist-community';
  static const String eventsDiscover = '/events-discover';
  static const String upcomingEvents = '/upcoming-events';
  static const String eventDetail = '/event-detail';

  static Map<String, WidgetBuilder> get routes => {
        userLogin: (context) => const UserLoginPage(),
        artistLogin: (context) => const ArtistLoginPage(),
        lyricsSearch: (context) => const LyricsSearchScreen(),
        eventsDiscover: (context) => const EventsDiscoverScreen(),
        upcomingEvents: (context) => const UpcomingEventsScreen(),
        eventDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final event = args is EventModel ? args : EventProvider().featuredEvent!;
          return EventDetailScreen(event: event);
        },
        moodSelection: (context) => const MoodSelectionScreen(),
        discover: (context) => const DiscoverScreen(),
        discoverArtists: (context) => const DiscoverArtistsScreen(),
        followingArtists: (context) => const FollowingArtistsScreen(),
        favouriteArtists: (context) => const FavouriteArtistsScreen(),
        editArtistProfile: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final artist = args is ArtistItem ? args : ArtistRepository.artists.first;
          return EditArtistProfileScreen(artist: artist);
        },
        artistProfile: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is ArtistItem) {
            return ArtistProfileScreen(artist: args);
          }
          return ArtistProfileScreen(
            artist: ArtistItem(
              id: '0',
              name: 'The Weeknd',
              genre: 'Pop',
              followerCount: '54.2M followers',
              imagePath: AppAssets.theWeekend,
              description: 'Global pop icon.',
            ),
          );
        },
        artistProfileSetup: (context) => const ArtistProfileSetupScreen(),
        artistViewProfile: (context) => const ArtistViewProfileScreen(),
        editProfile: (context) => const EditProfileScreen(),
        createPost: (context) => const CreatePostScreen(),
        artistVerification: (context) => const ArtistVerificationScreen(),
        userCommunity: (context) => const UserCommunityPage(),
        artistCommunity: (context) => const ArtistCommunityPage(),
        forgotPassword: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final role = args is AuthRole ? args : AuthRole.listener;
          return ForgotPasswordScreen(role: role);
        },
        checkYourInbox: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final role = args is AuthRole
              ? args
              : (args is Map ? args['role'] as AuthRole? : null) ?? AuthRole.listener;
          final email = args is Map ? args['email'] as String? : null;
          return CheckYourInboxScreen(role: role, email: email);
        },
      };
}
