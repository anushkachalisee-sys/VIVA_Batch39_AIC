import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../services/external_url_service.dart';
import '../../features/artist_view_profile/data/datasources/artist_view_profile_remote_datasource.dart';
import '../../features/artist_view_profile/data/repositories/artist_view_profile_repository_impl.dart';
import '../../features/artist_view_profile/domain/repositories/artist_view_profile_repository.dart';
import '../../features/artist_view_profile/domain/usecases/get_artist_view_profile.dart';
import '../../features/artist_view_profile/presentation/viewmodels/artist_view_profile_viewmodel.dart';
import '../../features/authentication/data/datasources/auth_remote_datasource.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/auth_state_changes_usecase.dart';
import '../../features/authentication/domain/usecases/get_current_user_usecase.dart';
import '../../features/authentication/domain/usecases/is_email_verified_usecase.dart';
import '../../features/authentication/domain/usecases/login_usecase.dart';
import '../../features/authentication/domain/usecases/register_usecase.dart';
import '../../features/authentication/domain/usecases/send_email_verification_usecase.dart';
import '../../features/authentication/domain/usecases/send_password_reset_usecase.dart';
import '../../features/authentication/domain/usecases/sign_out_usecase.dart';
import '../../features/authentication/domain/usecases/update_user_profile_usecase.dart';
import '../../features/authentication/presentation/providers/auth_provider.dart';
import '../../features/listener_profile/data/datasources/listener_profile_remote_datasource.dart';
import '../../features/listener_profile/data/repositories/listener_profile_repository_impl.dart';
import '../../features/listener_profile/domain/repositories/listener_profile_repository.dart';
import '../../features/listener_profile/domain/usecases/complete_listener_profile_usecase.dart';
import '../../features/listener_profile/domain/usecases/create_listener_profile_usecase.dart';
import '../../features/listener_profile/domain/usecases/get_listener_profile_usecase.dart';
import '../../features/listener_profile/domain/usecases/remove_listener_avatar_usecase.dart';
import '../../features/listener_profile/domain/usecases/replace_listener_avatar_usecase.dart';
import '../../features/listener_profile/domain/usecases/update_listener_profile_usecase.dart';
import '../../features/listener_profile/domain/usecases/upload_listener_avatar_usecase.dart';
import '../../features/listener_profile/presentation/viewmodels/listener_profile_viewmodel.dart';
import '../../features/music_discovery/data/datasources/artist_discovery_remote_datasource.dart';
import '../../features/music_discovery/data/datasources/artist_relations_remote_datasource.dart';
import '../../features/music_discovery/data/repositories/artist_discovery_repository_impl.dart';
import '../../features/music_discovery/data/repositories/artist_relations_repository_impl.dart';
import '../../features/music_discovery/domain/repositories/artist_discovery_repository.dart';
import '../../features/music_discovery/domain/repositories/artist_relations_repository.dart';
import '../../features/music_discovery/presentation/viewmodels/artist_discovery_viewmodel.dart';
import '../../features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';
import '../../features/music_preferences/data/datasources/music_preference_firestore_datasource.dart';
import '../../features/music_preferences/data/repositories/music_preference_repository_impl.dart';
import '../../features/music_preferences/domain/repositories/music_preference_repository.dart';
import '../../features/music_preferences/presentation/viewmodels/music_preferences_viewmodel.dart';
import '../../features/artist_dashboard/data/datasources/artist_post_remote_datasource.dart';
import '../../features/artist_dashboard/data/repositories/artist_post_repository_impl.dart';
import '../../features/artist_dashboard/domain/repositories/artist_post_repository.dart';
import '../../features/artist_dashboard/presentation/artist_post_provider.dart';
import '../../features/mood/data/datasources/mood_firestore_datasource.dart';
import '../../features/mood/data/repositories/mood_repository.dart';
import '../../features/mood/presentation/viewmodels/mood_viewmodel.dart';
import '../../features/artist_profile/data/datasources/artist_profile_remote_datasource.dart';
import '../../features/artist_profile/data/repositories/artist_profile_repository_impl.dart';
import '../../features/artist_profile/domain/repositories/artist_profile_repository.dart';
import '../../features/artist_profile/presentation/providers/artist_profile_provider.dart';
import '../../features/community/data/datasources/community_remote_datasource.dart';
import '../../features/community/data/repositories/community_repository_impl.dart';
import '../../features/community/domain/repositories/community_repository.dart';
import '../../features/community/presentation/providers/community_provider.dart';
import '../../features/events/data/datasources/event_remote_datasource.dart';
import '../../features/events/data/repositories/event_repository_impl.dart';
import '../../features/events/domain/repositories/event_repository.dart';
import '../../features/events/presentation/providers/artist_event_provider.dart';
import '../../features/events/presentation/providers/event_provider.dart';
import '../../features/events/presentation/viewmodels/event_details_viewmodel.dart';
import '../../features/search/data/datasources/search_remote_datasource.dart';
import '../../features/search/data/repositories/search_repository_impl.dart';
import '../../features/search/domain/entities/search_query_params.dart';
import '../../features/search/domain/repositories/search_repository.dart';
import '../../features/search/domain/usecases/clear_search_history_usecase.dart';
import '../../features/search/domain/usecases/get_search_history_usecase.dart';
import '../../features/search/domain/usecases/remove_search_history_item_usecase.dart';
import '../../features/search/domain/usecases/save_search_query_usecase.dart';
import '../../features/search/domain/usecases/search_items_usecase.dart';
import '../../features/search/presentation/viewmodels/search_viewmodel.dart';

/// Centralized Dependency Injection container for VIVA.
///
/// Handles Clean Architecture dependency registration and instantiation:
/// Firebase -> Remote Data Source -> Repository -> Use Cases -> AuthProvider.
class DependencyInjection {
  DependencyInjection._();

  // Singletons initialized once
  static FirebaseAuth? _firebaseAuth;
  static FirebaseFirestore? _firestore;
  static FirebaseStorage? _firebaseStorage;
  static FirebaseFunctions? _firebaseFunctions;
  static AuthRemoteDataSource? _authRemoteDataSource;
  static AuthRepository? _authRepository;
  static ListenerProfileRemoteDataSource? _listenerProfileRemoteDataSource;
  static ListenerProfileRepository? _listenerProfileRepository;
  static MusicPreferenceFirestoreDataSource?
  _musicPreferenceFirestoreDataSource;
  static MusicPreferenceRepository? _musicPreferenceRepository;
  static ArtistViewProfileRemoteDataSource? _artistViewProfileRemoteDataSource;
  static ArtistViewProfileRepository? _artistViewProfileRepository;
  static ArtistDiscoveryRemoteDataSource? _artistDiscoveryRemoteDataSource;
  static ArtistDiscoveryRepository? _artistDiscoveryRepository;
  static ArtistRelationsRemoteDataSource? _artistRelationsRemoteDataSource;
  static ArtistRelationsRepository? _artistRelationsRepository;
  static MoodFirestoreDataSource? _moodFirestoreDataSource;
  static MoodRepository? _moodRepository;
  static ArtistProfileRemoteDataSource? _artistProfileRemoteDataSource;
  static ArtistProfileRepository? _artistProfileRepository;
  static ArtistProfileProvider? _artistProfileProvider;
  static CommunityRemoteDataSource? _communityRemoteDataSource;
  static CommunityRepository? _communityRepository;
  static CommunityProvider? _communityProvider;
  static ArtistPostRemoteDataSource? _artistPostRemoteDataSource;
  static ArtistPostRepository? _artistPostRepository;
  static ArtistPostProvider? _artistPostProvider;
  static SearchRemoteDataSource? _searchRemoteDataSource;
  static SearchRepository? _searchRepository;
  static EventRemoteDataSource? _eventRemoteDataSource;
  static EventRepository? _eventRepository;
  static ExternalUrlService? _externalUrlService;

  // Use Cases
  static LoginUseCase? _loginUseCase;
  static RegisterUseCase? _registerUseCase;
  static SendPasswordResetUseCase? _sendPasswordResetUseCase;
  static GetCurrentUserUseCase? _getCurrentUserUseCase;
  static SignOutUseCase? _signOutUseCase;
  static AuthStateChangesUseCase? _authStateChangesUseCase;
  static SendEmailVerificationUseCase? _sendEmailVerificationUseCase;
  static UpdateUserProfileUseCase? _updateUserProfileUseCase;
  static IsEmailVerifiedUseCase? _isEmailVerifiedUseCase;

  // US04 Listener Profile Use Cases
  static GetListenerProfileUseCase? _getListenerProfileUseCase;
  static CreateListenerProfileUseCase? _createListenerProfileUseCase;
  static CompleteListenerProfileUseCase? _completeListenerProfileUseCase;
  static UpdateListenerProfileUseCase? _updateListenerProfileUseCase;
  static UploadListenerAvatarUseCase? _uploadListenerAvatarUseCase;
  static ReplaceListenerAvatarUseCase? _replaceListenerAvatarUseCase;
  static RemoveListenerAvatarUseCase? _removeListenerAvatarUseCase;

  // US12 Artist View Profile Use Cases
  static GetArtistViewProfileUseCase? _getArtistViewProfileUseCase;

  // US25 Search & Filters Use Cases
  static SearchItemsUseCase? _searchItemsUseCase;
  static GetSearchHistoryUseCase? _getSearchHistoryUseCase;
  static SaveSearchQueryUseCase? _saveSearchQueryUseCase;
  static RemoveSearchHistoryItemUseCase? _removeSearchHistoryItemUseCase;
  static ClearSearchHistoryUseCase? _clearSearchHistoryUseCase;

  // Presentation Provider
  static AuthProvider? _authProvider;

  // Getters for Core Firebase Instances
  static FirebaseAuth get firebaseAuth =>
      _firebaseAuth ??= FirebaseAuth.instance;

  static FirebaseFirestore get firestore =>
      _firestore ??= FirebaseFirestore.instance;

  static FirebaseStorage get firebaseStorage =>
      _firebaseStorage ??= FirebaseStorage.instance;

  static FirebaseFunctions get firebaseFunctions =>
      _firebaseFunctions ??= FirebaseFunctions.instance;

  // Getter for Remote Data Source
  static AuthRemoteDataSource get authRemoteDataSource =>
      _authRemoteDataSource ??= AuthRemoteDataSourceImpl(
        firebaseAuth: firebaseAuth,
        firestore: firestore,
      );

  // Getter for Repository Implementation
  static AuthRepository get authRepository => _authRepository ??=
      AuthRepositoryImpl(remoteDataSource: authRemoteDataSource);

  // Getters for US05 Music Preferences
  static MusicPreferenceFirestoreDataSource
  get musicPreferenceFirestoreDataSource =>
      _musicPreferenceFirestoreDataSource ??=
          MusicPreferenceFirestoreDataSourceImpl(
            firestore: firestore,
            firebaseAuth: firebaseAuth,
          );

  static MusicPreferenceRepository get musicPreferenceRepository =>
      _musicPreferenceRepository ??= MusicPreferenceRepositoryImpl(
        remoteDataSource: musicPreferenceFirestoreDataSource,
      );

  static MusicPreferencesViewModel createMusicPreferencesViewModel({
    MusicPreferenceRepository? repository,
  }) {
    return MusicPreferencesViewModel(
      repository: repository ?? musicPreferenceRepository,
    );
  }

  // Getters for US12 Artist View Profile
  static ArtistViewProfileRemoteDataSource
  get artistViewProfileRemoteDataSource =>
      _artistViewProfileRemoteDataSource ??=
          ArtistViewProfileRemoteDataSourceImpl(
            firestore: firestore,
            firebaseAuth: firebaseAuth,
          );

  static ArtistViewProfileRepository get artistViewProfileRepository =>
      _artistViewProfileRepository ??= ArtistViewProfileRepositoryImpl(
        remoteDataSource: artistViewProfileRemoteDataSource,
      );

  static GetArtistViewProfileUseCase get getArtistViewProfileUseCase =>
      _getArtistViewProfileUseCase ??= GetArtistViewProfileUseCase(
        artistViewProfileRepository,
      );

  static ArtistViewProfileViewModel createArtistViewProfileViewModel({
    ArtistViewProfileRepository? repository,
  }) {
    final repo = repository ?? artistViewProfileRepository;
    return ArtistViewProfileViewModel(
      getArtistViewProfileUseCase: repository != null
          ? GetArtistViewProfileUseCase(repo)
          : getArtistViewProfileUseCase,
    );
  }

  // Getters for Artist Discovery (Firestore-backed)
  static ArtistDiscoveryRemoteDataSource get artistDiscoveryRemoteDataSource =>
      _artistDiscoveryRemoteDataSource ??= ArtistDiscoveryRemoteDataSourceImpl(
        firestore: firestore,
      );

  static ArtistDiscoveryRepository get artistDiscoveryRepository =>
      _artistDiscoveryRepository ??= ArtistDiscoveryRepositoryImpl(
        remoteDataSource: artistDiscoveryRemoteDataSource,
      );

  static ArtistDiscoveryViewModel createArtistDiscoveryViewModel({
    ArtistDiscoveryRepository? repository,
  }) {
    return ArtistDiscoveryViewModel(
      repository: repository ?? artistDiscoveryRepository,
    );
  }

  // Getters for US11 Following & Favourite Artists (Firestore-backed)
  static ArtistRelationsRemoteDataSource get artistRelationsRemoteDataSource =>
      _artistRelationsRemoteDataSource ??= ArtistRelationsRemoteDataSourceImpl(
        firestore: firestore,
        firebaseAuth: firebaseAuth,
      );

  static ArtistRelationsRepository get artistRelationsRepository =>
      _artistRelationsRepository ??= ArtistRelationsRepositoryImpl(
        remoteDataSource: artistRelationsRemoteDataSource,
      );

  static ArtistRelationsViewModel createArtistRelationsViewModel({
    ArtistRelationsRepository? repository,
  }) {
    return ArtistRelationsViewModel(
      repository: repository ?? artistRelationsRepository,
    );
  }

  // Getters for Mood Recommendations (Firestore-backed)
  static MoodFirestoreDataSource get moodFirestoreDataSource =>
      _moodFirestoreDataSource ??= MoodFirestoreDataSourceImpl(
        firestore: firestore,
      );

  static MoodRepository get moodRepository => _moodRepository ??=
      MoodRepository(firestoreDataSource: moodFirestoreDataSource);

  static MoodViewModel createMoodViewModel({MoodRepository? repository}) {
    return MoodViewModel(repository: repository ?? moodRepository);
  }

  // Getters for US04 Listener Profile Management & Avatar Setup
  static ListenerProfileRemoteDataSource get listenerProfileRemoteDataSource =>
      _listenerProfileRemoteDataSource ??= ListenerProfileRemoteDataSourceImpl(
        firebaseAuth: firebaseAuth,
        firestore: firestore,
        storage: firebaseStorage,
      );

  static ListenerProfileRepository get listenerProfileRepository =>
      _listenerProfileRepository ??= ListenerProfileRepositoryImpl(
        remoteDataSource: listenerProfileRemoteDataSource,
      );

  static GetListenerProfileUseCase get getListenerProfileUseCase =>
      _getListenerProfileUseCase ??= GetListenerProfileUseCase(
        listenerProfileRepository,
      );

  static CreateListenerProfileUseCase get createListenerProfileUseCase =>
      _createListenerProfileUseCase ??= CreateListenerProfileUseCase(
        listenerProfileRepository,
      );

  static CompleteListenerProfileUseCase get completeListenerProfileUseCase =>
      _completeListenerProfileUseCase ??= CompleteListenerProfileUseCase(
        listenerProfileRepository,
      );

  static UpdateListenerProfileUseCase get updateListenerProfileUseCase =>
      _updateListenerProfileUseCase ??= UpdateListenerProfileUseCase(
        listenerProfileRepository,
      );

  static UploadListenerAvatarUseCase get uploadListenerAvatarUseCase =>
      _uploadListenerAvatarUseCase ??= UploadListenerAvatarUseCase(
        listenerProfileRepository,
      );

  static ReplaceListenerAvatarUseCase get replaceListenerAvatarUseCase =>
      _replaceListenerAvatarUseCase ??= ReplaceListenerAvatarUseCase(
        listenerProfileRepository,
      );

  static RemoveListenerAvatarUseCase get removeListenerAvatarUseCase =>
      _removeListenerAvatarUseCase ??= RemoveListenerAvatarUseCase(
        listenerProfileRepository,
      );

  static ListenerProfileViewModel createListenerProfileViewModel({
    ListenerProfileRepository? repository,
    bool showNotifications = true,
  }) {
    final repo = repository ?? listenerProfileRepository;
    return ListenerProfileViewModel(
      getListenerProfileUseCase: repository != null
          ? GetListenerProfileUseCase(repo)
          : getListenerProfileUseCase,
      createListenerProfileUseCase: repository != null
          ? CreateListenerProfileUseCase(repo)
          : createListenerProfileUseCase,
      completeListenerProfileUseCase: repository != null
          ? CompleteListenerProfileUseCase(repo)
          : completeListenerProfileUseCase,
      updateListenerProfileUseCase: repository != null
          ? UpdateListenerProfileUseCase(repo)
          : updateListenerProfileUseCase,
      uploadListenerAvatarUseCase: repository != null
          ? UploadListenerAvatarUseCase(repo)
          : uploadListenerAvatarUseCase,
      replaceListenerAvatarUseCase: repository != null
          ? ReplaceListenerAvatarUseCase(repo)
          : replaceListenerAvatarUseCase,
      removeListenerAvatarUseCase: repository != null
          ? RemoveListenerAvatarUseCase(repo)
          : removeListenerAvatarUseCase,
      showNotifications: showNotifications,
    );
  }

  // Getters for All 9 Domain Use Cases
  static LoginUseCase get loginUseCase =>
      _loginUseCase ??= LoginUseCase(authRepository);

  static RegisterUseCase get registerUseCase =>
      _registerUseCase ??= RegisterUseCase(authRepository);

  static SendPasswordResetUseCase get sendPasswordResetUseCase =>
      _sendPasswordResetUseCase ??= SendPasswordResetUseCase(authRepository);

  static GetCurrentUserUseCase get getCurrentUserUseCase =>
      _getCurrentUserUseCase ??= GetCurrentUserUseCase(authRepository);

  static SignOutUseCase get signOutUseCase =>
      _signOutUseCase ??= SignOutUseCase(authRepository);

  static AuthStateChangesUseCase get authStateChangesUseCase =>
      _authStateChangesUseCase ??= AuthStateChangesUseCase(authRepository);

  static SendEmailVerificationUseCase get sendEmailVerificationUseCase =>
      _sendEmailVerificationUseCase ??= SendEmailVerificationUseCase(
        authRepository,
      );

  static UpdateUserProfileUseCase get updateUserProfileUseCase =>
      _updateUserProfileUseCase ??= UpdateUserProfileUseCase(authRepository);

  static IsEmailVerifiedUseCase get isEmailVerifiedUseCase =>
      _isEmailVerifiedUseCase ??= IsEmailVerifiedUseCase(authRepository);

  // Getters for US31 Artist Posts & Announcements
  static ArtistPostRemoteDataSource get artistPostRemoteDataSource =>
      _artistPostRemoteDataSource ??= ArtistPostRemoteDataSourceImpl(
        firestore: firestore,
        firebaseAuth: firebaseAuth,
      );

  static ArtistPostRepository get artistPostRepository =>
      _artistPostRepository ??= ArtistPostRepositoryImpl(
        remoteDataSource: artistPostRemoteDataSource,
      );

  static ArtistPostProvider get artistPostProvider =>
      _artistPostProvider ??= createArtistPostProvider();

  static ArtistPostProvider createArtistPostProvider({
    ArtistPostRepository? repository,
  }) {
    return ArtistPostProvider(repository: repository ?? artistPostRepository);
  }

  // Getters for US30 Artist Profile Editing & Management
  static ArtistProfileRemoteDataSource get artistProfileRemoteDataSource =>
      _artistProfileRemoteDataSource ??= ArtistProfileRemoteDataSourceImpl(
        firestore: firestore,
        firebaseAuth: firebaseAuth,
        storage: firebaseStorage,
      );

  static ArtistProfileRepository get artistProfileRepository =>
      _artistProfileRepository ??= ArtistProfileRepositoryImpl(
        remoteDataSource: artistProfileRemoteDataSource,
      );

  static ArtistProfileProvider get artistProfileProvider =>
      _artistProfileProvider ??= createArtistProfileProvider();

  static ArtistProfileProvider createArtistProfileProvider({
    ArtistProfileRepository? repository,
  }) {
    return ArtistProfileProvider(
      repository: repository ?? artistProfileRepository,
    );
  }

  // Getters for US13 Public Fan Communities
  static CommunityRemoteDataSource get communityRemoteDataSource =>
      _communityRemoteDataSource ??= CommunityRemoteDataSourceImpl(
        firestore: firestore,
        firebaseAuth: firebaseAuth,
        functions: firebaseFunctions,
      );

  static CommunityRepository get communityRepository =>
      _communityRepository ??= CommunityRepositoryImpl(
        remoteDataSource: communityRemoteDataSource,
      );

  static CommunityProvider get communityProvider =>
      _communityProvider ??= createCommunityProvider();

  static CommunityProvider createCommunityProvider({
    CommunityRepository? repository,
  }) {
    return CommunityProvider(
      repository: repository ?? communityRepository,
    );
  }
  // Getters for US25 Search & Filters
  static SearchRemoteDataSource get searchRemoteDataSource =>
      _searchRemoteDataSource ??= SearchRemoteDataSourceImpl(
        firestore: firestore,
        firebaseAuth: firebaseAuth,
      );

  static SearchRepository get searchRepository =>
      _searchRepository ??= SearchRepositoryImpl(
        remoteDataSource: searchRemoteDataSource,
      );

  static SearchItemsUseCase get searchItemsUseCase =>
      _searchItemsUseCase ??= SearchItemsUseCase(searchRepository);

  static GetSearchHistoryUseCase get getSearchHistoryUseCase =>
      _getSearchHistoryUseCase ??= GetSearchHistoryUseCase(searchRepository);

  static SaveSearchQueryUseCase get saveSearchQueryUseCase =>
      _saveSearchQueryUseCase ??= SaveSearchQueryUseCase(searchRepository);

  static RemoveSearchHistoryItemUseCase get removeSearchHistoryItemUseCase =>
      _removeSearchHistoryItemUseCase ??=
          RemoveSearchHistoryItemUseCase(searchRepository);

  static ClearSearchHistoryUseCase get clearSearchHistoryUseCase =>
      _clearSearchHistoryUseCase ??=
          ClearSearchHistoryUseCase(searchRepository);

  static SearchViewModel createSearchViewModel({
    SearchRepository? repository,
    SearchCategoryFilter initialCategory = SearchCategoryFilter.all,
  }) {
    return SearchViewModel(
      searchItemsUseCase: repository != null
          ? SearchItemsUseCase(repository)
          : searchItemsUseCase,
      getSearchHistoryUseCase: repository != null
          ? GetSearchHistoryUseCase(repository)
          : getSearchHistoryUseCase,
      saveSearchQueryUseCase: repository != null
          ? SaveSearchQueryUseCase(repository)
          : saveSearchQueryUseCase,
      removeSearchHistoryItemUseCase: repository != null
          ? RemoveSearchHistoryItemUseCase(repository)
          : removeSearchHistoryItemUseCase,
      clearSearchHistoryUseCase: repository != null
          ? ClearSearchHistoryUseCase(repository)
          : clearSearchHistoryUseCase,
      initialCategory: initialCategory,
    );
  }

  static ExternalUrlService get externalUrlService =>
      _externalUrlService ??= UrlLauncherExternalUrlService();

  // Getters for US38 Events Backend
  static EventRemoteDataSource get eventRemoteDataSource =>
      _eventRemoteDataSource ??= EventRemoteDataSourceImpl(
        firestore: firestore,
        firebaseAuth: firebaseAuth,
      );

  static EventRepository get eventRepository => _eventRepository ??=
      EventRepositoryImpl(remoteDataSource: eventRemoteDataSource);

  static EventProvider createEventProvider({
    EventRepository? repository,
    ArtistRelationsRepository? artistRelationsRepository,
    MusicPreferenceRepository? musicPreferenceRepository,
  }) {
    return EventProvider(
      repository: repository ?? eventRepository,
      artistRelationsRepository:
          artistRelationsRepository ?? DependencyInjection.artistRelationsRepository,
      musicPreferenceRepository:
          musicPreferenceRepository ?? DependencyInjection.musicPreferenceRepository,
    );
  }

  static ArtistEventProvider createArtistEventProvider({
    EventRepository? repository,
  }) {
    return ArtistEventProvider(repository: repository ?? eventRepository);
  }

  static EventDetailsViewModel createEventDetailsViewModel({
    EventRepository? repository,
    ExternalUrlService? urlService,
    EventProvider? eventProvider,
  }) {
    return EventDetailsViewModel(
      eventRepository: repository ?? eventRepository,
      externalUrlService: urlService ?? externalUrlService,
      eventProvider: eventProvider,
    );
  }

  /// Returns a centralized, lazy-initialized instance of [AuthProvider]
  /// with all nine required domain use cases injected.
  static AuthProvider get authProvider =>
      _authProvider ??= createAuthProvider();

  /// Factory method to construct a fresh [AuthProvider] instance with all 9 use cases.
  static AuthProvider createAuthProvider() {
    return AuthProvider(
      loginUseCase: loginUseCase,
      registerUseCase: registerUseCase,
      sendPasswordResetUseCase: sendPasswordResetUseCase,
      getCurrentUserUseCase: getCurrentUserUseCase,
      signOutUseCase: signOutUseCase,
      authStateChangesUseCase: authStateChangesUseCase,
      sendEmailVerificationUseCase: sendEmailVerificationUseCase,
      updateUserProfileUseCase: updateUserProfileUseCase,
      isEmailVerifiedUseCase: isEmailVerifiedUseCase,
    );
  }

  /// Resets DI container singletons (useful for testing or session isolation).
  @visibleForTesting
  static void reset() {
    _communityProvider?.dispose();
    _communityProvider = null;
    _communityRemoteDataSource = null;
    _communityRepository = null;
    _artistProfileProvider?.dispose();
    _artistProfileProvider = null;
    _artistProfileRemoteDataSource = null;
    _artistProfileRepository = null;
    _artistPostProvider?.dispose();
    _artistPostProvider = null;
    _artistPostRemoteDataSource = null;
    _artistPostRepository = null;
    _authProvider?.dispose();
    _authProvider = null;
    _firebaseAuth = null;
    _firestore = null;
    _firebaseStorage = null;
    _firebaseFunctions = null;
    _authRemoteDataSource = null;
    _authRepository = null;
    _listenerProfileRemoteDataSource = null;
    _listenerProfileRepository = null;
    _musicPreferenceFirestoreDataSource = null;
    _musicPreferenceRepository = null;
    _artistViewProfileRemoteDataSource = null;
    _artistViewProfileRepository = null;
    _artistDiscoveryRemoteDataSource = null;
    _artistDiscoveryRepository = null;
    _artistRelationsRemoteDataSource = null;
    _artistRelationsRepository = null;
    _moodFirestoreDataSource = null;
    _moodRepository = null;
    _searchRemoteDataSource = null;
    _searchRepository = null;
    _eventRemoteDataSource = null;
    _eventRepository = null;
    _externalUrlService = null;
    _getArtistViewProfileUseCase = null;
    _searchItemsUseCase = null;
    _getSearchHistoryUseCase = null;
    _saveSearchQueryUseCase = null;
    _removeSearchHistoryItemUseCase = null;
    _clearSearchHistoryUseCase = null;
    _loginUseCase = null;
    _registerUseCase = null;
    _sendPasswordResetUseCase = null;
    _getCurrentUserUseCase = null;
    _signOutUseCase = null;
    _authStateChangesUseCase = null;
    _sendEmailVerificationUseCase = null;
    _updateUserProfileUseCase = null;
    _isEmailVerifiedUseCase = null;
    _getListenerProfileUseCase = null;
    _createListenerProfileUseCase = null;
    _completeListenerProfileUseCase = null;
    _updateListenerProfileUseCase = null;
    _uploadListenerAvatarUseCase = null;
    _replaceListenerAvatarUseCase = null;
    _removeListenerAvatarUseCase = null;
  }
}
