import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/posts/data/models/post_item_model.dart';
import 'package:viva/features/posts/presentation/screens/photo_upload_screen.dart';
import 'package:viva/features/posts/presentation/screens/photo_post_display_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_upload_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_post_display_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/create_post_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/new_release_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/project_update_screen.dart';
import 'package:viva/features/artist_profile/presentation/artist_profile_screen.dart';
import 'package:viva/features/artist_profile/presentation/artist_profile_setup_screen.dart';
import 'package:viva/features/artist_profile/presentation/artist_verification_screen.dart';
import 'package:viva/features/artist_profile/presentation/edit_artist_profile_screen.dart';
import 'package:viva/features/artist_view_profile/presentation/screens/artist_view_profile_screen.dart';
import 'package:viva/features/authentication/presentation/artist/artist_login_page.dart';
import 'package:viva/features/authentication/presentation/artist/artist_registration_screen.dart';
import 'package:viva/features/authentication/presentation/listener/registration_screen.dart';
import 'package:viva/features/authentication/presentation/listener/user_login_page.dart';
import 'package:viva/features/authentication/presentation/password/check_your_inbox_screen.dart';
import 'package:viva/features/authentication/presentation/password/forgot_password_screen.dart';
import 'package:viva/features/community/presentation/pages/artist_community_page.dart';
import 'package:viva/features/community/presentation/pages/artist_discussions_screen.dart';
import 'package:viva/features/community/presentation/pages/community_post_detail_screen.dart';
import 'package:viva/features/community/presentation/pages/discussion_details_screen.dart';
import 'package:viva/features/community/presentation/pages/start_discussion_screen.dart';
import 'package:viva/features/community/presentation/pages/user_community_page.dart';
import 'package:viva/features/community/presentation/widgets/fan_post_card.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/presentation/pages/event_detail_screen.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';
import 'package:viva/features/events/presentation/pages/upcoming_events_screen.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/lyrics/presentation/lyrics_search_screen.dart';
import 'package:viva/features/mood/presentation/pages/mood_selection_page.dart';
import 'package:viva/features/music_discovery/data/models/artist_item.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_artists_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/favourite_artists_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/following_artists_screen.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_screen.dart';
import 'package:viva/features/profile/presentation/listener/pages/edit_profile_screen.dart';
import 'package:viva/features/sharing/data/models/shared_playlist_model.dart';
import 'package:viva/features/sharing/data/models/shared_song_model.dart';
import 'package:viva/features/sharing/presentation/pages/shared_playlist_screen.dart';
import 'package:viva/features/sharing/presentation/pages/shared_song_screen.dart';
import 'package:viva/shared/enums/auth_role.dart';

class AppRoutes {
  static const String userLogin = '/user-login';
  static const String artistLogin = '/artist-login';
  static const String registration = '/registration';
  static const String artistRegistration = '/artist-registration';
  static const String lyricsSearch = '/lyrics-search';
  static const String moodSelection = '/mood-selection';
  static const String discover = '/discover';
  static const String musicPreferences = '/music-preferences';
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
  static const String newRelease = '/artist-new-release';
  static const String projectUpdate = '/artist-project-update';
  static const String artistVerification = '/artist-verification';
  static const String userCommunity = '/user-community';
  static const String artistCommunity = '/artist-community';
  static const String eventsDiscover = '/events-discover';
  static const String upcomingEvents = '/upcoming-events';
  static const String eventDetail = '/event-detail';
  static const String artistDiscussions = '/artist-discussions';
  static const String discussionDetails = '/discussion-details';
  static const String communityPostDetail = '/community-post-detail';
  static const String sharedSong = '/shared-song';
  static const String sharedPlaylist = '/shared-playlist';
  static const String startDiscussion = '/start-discussion';
  static const String photoUpload = '/photo-upload';
  static const String photoPostDisplay = '/photo-post-display';
  static const String videoUpload = '/video-upload';
  static const String videoPostDisplay = '/video-post-display';

  static Map<String, WidgetBuilder> get routes => {
        userLogin: (context) => const UserLoginPage(),
        artistLogin: (context) => const ArtistLoginPage(),
        registration: (context) => const RegistrationScreen(),
        artistRegistration: (context) => const ArtistRegistrationScreen(),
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
        musicPreferences: (context) => const MusicPreferencesScreen(),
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
        newRelease: (context) => const NewReleaseScreen(),
        projectUpdate: (context) => const ProjectUpdateScreen(),
        artistVerification: (context) => const ArtistVerificationScreen(),
        userCommunity: (context) => const UserCommunityPage(),
        artistCommunity: (context) => const ArtistCommunityPage(),
        artistDiscussions: (context) => const ArtistDiscussionsScreen(),
        discussionDetails: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final post = args is FanPostModel
              ? args
              : FanPostModel(
                  id: 'default',
                  username: 'Luna Rae',
                  handle: '@lunarae',
                  avatarUrl: AppAssets.lanaDelRey,
                  timeAgo: '2h ago',
                  genreBadge: 'Artist • Verified',
                  content: 'Hey Moonies! 🌙 Working on the acoustic version of Eclipse.',
                  category: 'Questions',
                  likesCount: 1420,
                  commentsCount: 312,
                  isLiked: true,
                );
          return DiscussionDetailsScreen(post: post);
        },
        communityPostDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final post = args is FanPostModel ? args : null;
          return CommunityPostDetailScreen(post: post);
        },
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
        sharedSong: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final song = args is SharedSongModel ? args : SharedSongModel.defaultSample();
          return SharedSongScreen(song: song);
        },
        sharedPlaylist: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final playlist = args is SharedPlaylistModel ? args : SharedPlaylistModel.defaultSample();
          return SharedPlaylistScreen(playlist: playlist);
        },
        startDiscussion: (context) => const StartDiscussionScreen(),
        photoUpload: (context) => const PhotoUploadScreen(),
        photoPostDisplay: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final post = args is PostItemModel ? args : null;
          return PhotoPostDisplayScreen(post: post);
        },
        videoUpload: (context) => const VideoUploadScreen(),
        videoPostDisplay: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final post = args is PostItemModel ? args : null;
          return VideoPostDisplayScreen(post: post);
        },
      };
}
