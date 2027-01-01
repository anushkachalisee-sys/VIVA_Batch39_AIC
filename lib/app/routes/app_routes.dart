import 'package:flutter/material.dart';

import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/account_settings/presentation/screens/change_password_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/my_reports_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/password_updated_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/privacy_settings_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/report_content_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/report_details_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/report_model.dart';
import 'package:viva/features/account_settings/presentation/screens/report_success_screen.dart';
import 'package:viva/features/account_settings/presentation/screens/settings_screen.dart';
import 'package:viva/features/artist_dashboard/data/models/poll_model.dart';
import 'package:viva/features/artist_dashboard/data/artist_post_model.dart';
import 'package:viva/features/artist_dashboard/presentation/artist_fan_interactions_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/comment_reply_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/create_post_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/ask_question_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/create_poll_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/fan_questions_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/artist_content_management_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/edit_post_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/edit_announcement_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/artist_poll_results_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/new_release_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/poll_response_summary_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/project_update_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/question_answer_screen.dart';
import 'package:viva/features/artist_profile/presentation/artist_profile_screen.dart';
import 'package:viva/features/artist_profile/presentation/artist_profile_setup_screen.dart';
import 'package:viva/features/artist_profile/presentation/artist_verification_screen.dart';
import 'package:viva/features/artist_profile/presentation/edit_artist_profile_screen.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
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
import 'package:viva/features/community_notifications/data/models/community_notification_model.dart';
import 'package:viva/features/community_notifications/presentation/pages/community_alert_detail_page.dart';
import 'package:viva/features/community_notifications/presentation/pages/community_notifications_page.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/presentation/pages/add_event_screen.dart';
import 'package:viva/features/events/presentation/pages/event_detail_screen.dart';
import 'package:viva/features/events/presentation/pages/event_location_screen.dart';
import 'package:viva/features/events/presentation/pages/event_preview_screen.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';
import 'package:viva/features/events/presentation/pages/upcoming_events_screen.dart';
import 'package:viva/features/events/presentation/pages/saved_events_screen.dart';
import 'package:viva/features/events/presentation/pages/event_reminder_settings_screen.dart';
import 'package:viva/features/events/presentation/pages/event_notifications_screen.dart';
import 'package:viva/features/events/presentation/pages/concert_buddies_screen.dart';
import 'package:viva/features/events/presentation/pages/attendee_profile_screen.dart';
import 'package:viva/features/events/data/models/concert_buddy_model.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/listener_profile/presentation/pages/achievements_screen.dart';
import 'package:viva/features/listener_profile/presentation/pages/earned_badges_screen.dart';
import 'package:viva/features/listener_profile/presentation/pages/edit_profile_screen.dart';
import 'package:viva/features/lyrics/presentation/lyrics_search_screen.dart';
import 'package:viva/features/mood/presentation/pages/mood_selection_page.dart';
import 'package:viva/features/music_discovery/data/models/artist_item.dart';
import 'package:viva/features/music_discovery/data/models/followed_artist_notification_model.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_artists_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/favourite_artists_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/followed_artist_notification_detail_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/followed_artist_notifications_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/following_artists_screen.dart';
import 'package:viva/features/music_matching/domain/entities/music_match_user.dart';
import 'package:viva/features/music_matching/presentation/match_details_screen.dart';
import 'package:viva/features/music_matching/presentation/music_compatibility_screen.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_screen.dart';
import 'package:viva/features/music_taste_matching/data/mock_listener_data.dart';
import 'package:viva/features/music_taste_matching/domain/entities/listener_match_profile.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/listener_discovery_screen.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/listener_search_screen.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/similar_taste_profile_screen.dart';
import 'package:viva/features/music_taste_matching/presentation/screens/taste_comparison_screen.dart';
import 'package:viva/features/posts/data/models/post_item_model.dart';
import 'package:viva/features/posts/presentation/screens/photo_post_display_screen.dart';
import 'package:viva/features/posts/presentation/screens/photo_upload_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_post_display_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_upload_screen.dart';
import 'package:viva/features/search/domain/entities/search_query_params.dart';
import 'package:viva/features/search/presentation/search_screen.dart';
import 'package:viva/features/sharing/data/models/shared_playlist_model.dart';
import 'package:viva/features/sharing/data/models/shared_song_model.dart';
import 'package:viva/features/sharing/presentation/pages/shared_playlist_screen.dart';
import 'package:viva/features/sharing/presentation/pages/shared_song_screen.dart';
import 'package:viva/shared/enums/auth_role.dart';

/// Navigation routes for VIVA.
class AppRoutes {
  static const String userLogin = '/user-login';
  static const String artistLogin = '/artist-login';
  static const String registration = '/registration';
  static const String artistRegistration = '/artist-registration';
  static const String lyricsSearch = '/lyrics-search';
  static const String moodSelection = '/mood-selection';
  static const String discover = '/discover';
  static const String search = '/search';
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
  static const String createPoll = '/create-poll';
  static const String fanQuestions = '/fan-questions';
  static const String askQuestion = '/ask-question';
  static const String artistContentManagement = '/artist-content-management';
  static const String editPost = '/artist-edit-post';
  static const String editAnnouncement = '/artist-edit-announcement';
  static const String newRelease = '/artist-new-release';
  static const String projectUpdate = '/artist-project-update';
  static const String artistVerification = '/artist-verification';
  static const String artistFanInteractions = '/artist-fan-interactions';
  static const String artistPollResults = '/artist-poll-results';
  static const String pollResponseSummary = '/poll-response-summary';
  static const String commentReply = '/comment-reply';
  static const String questionAnswer = '/question-answer';
  static const String userCommunity = '/user-community';
  static const String artistCommunity = '/artist-community';
  static const String eventsDiscover = '/events-discover';
  static const String upcomingEvents = '/upcoming-events';
  static const String savedEvents = '/saved-events';
  static const String eventDetail = '/event-detail';
  static const String addEvent = '/artist-add-event';
  static const String eventPreview = '/artist-event-preview';
  static const String eventLocation = '/event-location';
  static const String concertBuddies = '/concert-buddies';
  static const String attendeeProfile = '/attendee-profile';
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
  static const String musicCompatibility = '/music-compatibility';
  static const String matchDetails = '/match-details';
  static const String listenerDiscovery = '/listener-discovery';
  static const String listenerSearch = '/listener-search';
  static const String similarTasteProfile = '/similar-taste-profile';
  static const String tasteComparison = '/taste-comparison';
  static const String settings = '/settings';
  static const String privacySettings = '/privacy-settings';
  static const String changePassword = '/change-password';
  static const String passwordUpdated = '/password-updated';
  static const String eventReminderSettings = '/event-reminder-settings';
  static const String notifications = '/notifications';
  static const String communityNotifications = '/community-notifications';
  static const String communityAlertDetail = '/community-alert-detail';
  static const String followedArtistNotifications = '/followed-artist-notifications';
  static const String followedArtistNotificationDetail = '/followed-artist-notification-detail';
  static const String reportContent = '/report-content';
  static const String reportSuccess = '/report-success';
  static const String myReports = '/my-reports';
  static const String reportDetails = '/report-details';
  static const String achievements = '/achievements';
  static const String earnedBadges = '/earned-badges';

  static Map<String, WidgetBuilder> get routes => {
        userLogin: (context) => const UserLoginPage(),
        artistLogin: (context) => const ArtistLoginPage(),
        registration: (context) => const RegistrationScreen(),
        artistRegistration: (context) => const ArtistRegistrationScreen(),
        lyricsSearch: (context) => const LyricsSearchScreen(),
        eventsDiscover: (context) => const EventsDiscoverScreen(),
        upcomingEvents: (context) => const UpcomingEventsScreen(),
        savedEvents: (context) => const SavedEventsScreen(),
        eventReminderSettings: (context) => const EventReminderSettingsScreen(),
        notifications: (context) => const EventNotificationsScreen(),
        eventDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is EventModel) {
            return EventDetailScreen(event: args);
          }
          if (args is String && args.trim().isNotEmpty) {
            return EventDetailScreen(eventId: args.trim());
          }
          if (args is Map) {
            if (args['event'] is EventModel) {
              return EventDetailScreen(event: args['event'] as EventModel);
            }
            if (args['eventId'] is String &&
                (args['eventId'] as String).trim().isNotEmpty) {
              return EventDetailScreen(
                eventId: (args['eventId'] as String).trim(),
              );
            }
          }
          return const EventDetailScreen();
        },
        addEvent: (context) => const AddEventScreen(),
        eventPreview: (context) => const EventPreviewScreen(),
        communityNotifications: (context) => const CommunityNotificationsPage(),
        followedArtistNotifications: (context) => const FollowedArtistNotificationsScreen(),
        followedArtistNotificationDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final notification = args is FollowedArtistNotificationModel
              ? args
              : FollowedArtistNotificationModel.sampleNotifications.first;
          return FollowedArtistNotificationDetailScreen(notification: notification);
        },
        communityAlertDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final notification = args is CommunityNotificationModel
              ? args
              : CommunityNotificationModel.dummyNotifications.first;
          return CommunityAlertDetailPage(notification: notification);
        },
        eventLocation: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final event = args is EventModel ? args : EventProvider().featuredEvent!;
          return EventLocationScreen(event: event);
        },
        concertBuddies: (context) => const ConcertBuddiesScreen(),
        attendeeProfile: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final attendee = args is AttendeeModel ? args : MockConcertBuddyData.getAttendeesForConcert('concert_1').first;
          return AttendeeProfileScreen(attendee: attendee);
        },
        moodSelection: (context) => const MoodSelectionScreen(),
        discover: (context) => const DiscoverScreen(),
        search: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          String rawCategory = 'All';
          if (args is String && args.trim().isNotEmpty) {
            rawCategory = args.trim();
          } else if (args is Map && args['initialCategory'] is String) {
            final mapCategory = (args['initialCategory'] as String).trim();
            if (mapCategory.isNotEmpty) {
              rawCategory = mapCategory;
            }
          }
          final categoryFilter = SearchCategoryFilter.fromLabel(rawCategory);
          return SearchScreen(initialCategory: categoryFilter.label);
        },
        musicPreferences: (context) => const MusicPreferencesScreen(),
        discoverArtists: (context) => const DiscoverArtistsScreen(),
        followingArtists: (context) => const FollowingArtistsScreen(),
        favouriteArtists: (context) => const FavouriteArtistsScreen(),
        musicCompatibility: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final matchUser = args is MusicMatchUser ? args : null;
          return MusicCompatibilityScreen(initialMatchUser: matchUser);
        },
        matchDetails: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final matchUser = args is MusicMatchUser ? args : MusicMatchUser.sampleUsers.first;
          return MatchDetailsScreen(matchUser: matchUser);
        },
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
        artistViewProfile: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is ArtistViewProfileEntity) {
            return ArtistViewProfileScreen(artist: args);
          }
          if (args is String && args.trim().isNotEmpty) {
            return ArtistViewProfileScreen(artistId: args.trim());
          }
          if (args is Map && args['artistId'] is String) {
            return ArtistViewProfileScreen(
              artistId: (args['artistId'] as String).trim(),
            );
          }
          return const ArtistViewProfileScreen();
        },
        editProfile: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final isOnboarding =
              args is bool ? args : (args is Map && args['isOnboarding'] == true);
          return EditProfileScreen(isOnboarding: isOnboarding);
        },
        createPost: (context) => const CreatePostScreen(),
        createPoll: (context) => const CreatePollScreen(),
        fanQuestions: (context) => const FanQuestionsScreen(),
        askQuestion: (context) => const AskQuestionScreen(),
        artistContentManagement: (context) => const ArtistContentManagementScreen(),
        editPost: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final post = args is ArtistPostModel ? args : null;
          if (post == null) {
            return const Scaffold(body: Center(child: Text('Invalid post data')));
          }
          return EditPostScreen(post: post);
        },
        editAnnouncement: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final post = args is ArtistPostModel ? args : null;
          if (post == null) {
            return const Scaffold(body: Center(child: Text('Invalid announcement data')));
          }
          return EditAnnouncementScreen(announcement: post);
        },
        newRelease: (context) => const NewReleaseScreen(),
        projectUpdate: (context) => const ProjectUpdateScreen(),
        artistVerification: (context) => const ArtistVerificationScreen(),
        artistFanInteractions: (context) => const ArtistFanInteractionsScreen(),
        artistPollResults: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final initialPollId = args is String ? args : null;
          return ArtistPollResultsScreen(initialPollId: initialPollId);
        },
        pollResponseSummary: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final poll = args is PollModel ? args : PollModel.samplePolls.first;
          return PollResponseSummaryScreen(poll: poll);
        },
        commentReply: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final interaction = args is FanInteractionModel ? args : FanInteractionModel.defaultSample;
          return CommentReplyScreen(interaction: interaction);
        },
        questionAnswer: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final interaction = args is FanInteractionModel ? args : FanInteractionModel.defaultSample;
          return QuestionAnswerScreen(interaction: interaction);
        },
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
        listenerDiscovery: (context) => const ListenerDiscoveryScreen(),
        listenerSearch: (context) => const ListenerSearchScreen(),
        similarTasteProfile: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final listener = args is ListenerMatchProfile
              ? args
              : MockListenerData.recommendedListeners.first;
          return SimilarTasteProfileScreen(listener: listener);
        },
        tasteComparison: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final listener = args is ListenerMatchProfile
              ? args
              : MockListenerData.recommendedListeners.first;
          return TasteComparisonScreen(listener: listener);
        },
        settings: (context) => const SettingsScreen(),
        privacySettings: (context) => const PrivacySettingsScreen(),
        changePassword: (context) => const ChangePasswordScreen(),
        passwordUpdated: (context) => const PasswordUpdatedScreen(),
        reportContent: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final content = args is ReportableContent ? args : ReportableContent.defaultContent();
          return ReportContentScreen(content: content);
        },
        reportSuccess: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final reportId = args is String ? args : '#VIVA-REP-78492';
          return ReportSuccessScreen(reportId: reportId);
        },
        myReports: (context) => const MyReportsScreen(),
        reportDetails: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final report = args is ReportItem ? args : ReportItem.defaultSample();
          return ReportDetailsScreen(report: report);
        },
        achievements: (context) => const AchievementsScreen(),
        earnedBadges: (context) => const EarnedBadgesScreen(),
      };
}
