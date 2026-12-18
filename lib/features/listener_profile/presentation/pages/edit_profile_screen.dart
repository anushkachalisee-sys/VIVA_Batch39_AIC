import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/di/dependency_injection.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/custom_text_field.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_navigation.dart';
import 'package:viva/features/music_preferences/presentation/widgets/preference_chip.dart';
import 'package:viva/shared/domain/entities/user_entity.dart';

import '../../domain/repositories/listener_profile_repository.dart';
import '../viewmodels/listener_profile_viewmodel.dart';
import '../widgets/change_profile_photo_bottom_sheet.dart';

/// Edit Profile screen allowing users to edit Full Name, Username, Bio (with 150 char counter),
/// Location, Profile Photo, and Music Preferences.
///
/// When [isOnboarding] is `true`, saving completes listener profile setup and
/// advances to the next onboarding destination (US05 Music Preferences or Home)
/// instead of popping back.
class EditProfileScreen extends StatefulWidget {
  final bool isOnboarding;

  const EditProfileScreen({
    super.key,
    this.isOnboarding = false,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _locationController;

  final ImagePicker _imagePicker = ImagePicker();

  ListenerProfileViewModel? _viewModel;
  bool _ownsViewModel = false;
  bool _hasInitializedFromViewModel = false;
  bool _isPickingImage = false;
  bool _isAdvancingOnboarding = false;
  bool _isOnboarding = false;
  String? _remoteAvatarUrl;
  final Set<String> _selectedGenres = {
    'Pop',
    'Alternative',
    'R&B',
    'Indie',
    'Electronic',
  };

  static const List<String> _availableGenres = [
    'Pop',
    'Alternative',
    'Hip-Hop',
    'R&B',
    'Rock',
    'Indie',
    'Electronic',
    'Jazz',
    'Classical',
    'Folk',
    'Acoustic',
    'Bollywood',
    'Nepali',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Anushka');
    _usernameController = TextEditingController(text: 'anushka');
    _bioController = TextEditingController(
      text: 'Music lover • Concert explorer',
    );
    _locationController = TextEditingController(text: 'Kathmandu, Nepal');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    _isOnboarding =
        widget.isOnboarding ||
        (routeArgs is bool && routeArgs) ||
        (routeArgs is Map && routeArgs['isOnboarding'] == true);

    if (_viewModel == null) {
      final provided = _readOptionalViewModel(context);
      if (provided != null) {
        _viewModel = provided;
        _ownsViewModel = false;
      } else if (Firebase.apps.isNotEmpty) {
        _viewModel = DependencyInjection.createListenerProfileViewModel();
        _ownsViewModel = true;
      }
    }

    if (!_hasInitializedFromViewModel && _viewModel != null) {
      _hasInitializedFromViewModel = true;
      final existingProfile = _viewModel!.profile;
      if (existingProfile != null) {
        _applyProfileToControllers(existingProfile);
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!mounted || _viewModel == null) return;
          final loaded = await _viewModel!.loadProfile(notifyOnError: false);
          if (!mounted) return;
          if (loaded != null) {
            setState(() {
              _applyProfileToControllers(loaded);
            });
          } else if (!_viewModel!.hasError) {
            setState(() {
              _nameController.clear();
              _usernameController.clear();
              _bioController.clear();
              _locationController.clear();
              _remoteAvatarUrl = null;
            });
          }
        });
      }
    }
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel?.dispose();
    }
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  ListenerProfileViewModel? _readOptionalViewModel(BuildContext context) {
    try {
      return Provider.of<ListenerProfileViewModel>(context, listen: false);
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _applyProfileToControllers(UserEntity profile) {
    _nameController.text = profile.displayName.trim();
    _usernameController.text = profile.username?.trim() ?? '';
    _bioController.text = profile.bio ?? '';
    _locationController.text = profile.location ?? '';
    _remoteAvatarUrl = profile.photoUrl;
  }

  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else {
        _selectedGenres.add(genre);
      }
    });
  }

  Future<void> _pickAndUploadAvatar(ImageSource source) async {
    if (_isPickingImage || (_viewModel?.isBusy ?? false)) {
      return;
    }

    final viewModel = _viewModel;
    if (viewModel == null) {
      await AppNotifications.showInfo(
        'Please sign in to update your profile photo.',
      );
      return;
    }

    setState(() {
      _isPickingImage = true;
    });

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(source: source);
      if (pickedFile == null) {
        // User canceled image selection.
        return;
      }

      final path = pickedFile.path.trim();
      if (path.isEmpty) {
        await AppNotifications.showError(
          'Selected image could not be accessed. Please try again.',
        );
        return;
      }

      final imageFile = File(path);
      final existingAvatarUrl = viewModel.profile?.photoUrl?.trim();
      final hasExistingAvatar =
          existingAvatarUrl != null && existingAvatarUrl.isNotEmpty;

      final success = hasExistingAvatar
          ? await viewModel.replaceAvatar(imageFile)
          : await viewModel.uploadAvatar(imageFile);

      if (!mounted) return;
      if (success) {
        setState(() {
          _remoteAvatarUrl = viewModel.profile?.photoUrl;
        });
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      final code = e.code.trim().toLowerCase();
      if (code == 'camera_access_denied' ||
          code == 'photo_access_denied' ||
          code == 'permission_denied') {
        final sourceLabel =
            source == ImageSource.camera ? 'Camera' : 'Photo library';
        await AppNotifications.showWarning(
          '$sourceLabel permission is required to select a profile photo. Please enable it in app settings.',
        );
      } else {
        await AppNotifications.showError(
          e,
          fallbackMessage:
              'Unable to select image right now. Please try again.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      await AppNotifications.showError(
        e,
        fallbackMessage:
            'Unable to select image right now. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _showChangePhotoBottomSheet() {
    if (_isPickingImage || (_viewModel?.isBusy ?? false)) {
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return ChangeProfilePhotoBottomSheet(
          onGalleryTap: () {
            Navigator.pop(sheetContext);
            unawaited(_pickAndUploadAvatar(ImageSource.gallery));
          },
          onCameraTap: () {
            Navigator.pop(sheetContext);
            unawaited(_pickAndUploadAvatar(ImageSource.camera));
          },
          onRemoveTap: () async {
            Navigator.pop(sheetContext);
            final viewModel = _viewModel;
            if (viewModel != null) {
              if (viewModel.isBusy || _isPickingImage) return;
              final removed = await viewModel.removeAvatar();
              if (!mounted) return;
              if (removed) {
                setState(() {
                  _remoteAvatarUrl = viewModel.profile?.photoUrl;
                });
              }
            } else {
              setState(() {
                _remoteAvatarUrl = null;
              });
              _showSnackBar('Profile photo removed');
            }
          },
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.primaryPurple),
        ),
      ),
    );
  }

  Future<void> _handleSaveChanges() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final viewModel = _viewModel;
    if (viewModel == null) {
      _showSnackBar('Profile updated successfully!');
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) Navigator.pop(context);
      });
      return;
    }

    if (viewModel.isBusy || _isPickingImage || _isAdvancingOnboarding) return;

    final displayName = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final bio = _bioController.text.trim();
    final location = _locationController.text.trim();

    final bool success;
    if (viewModel.hasProfile && viewModel.isListenerProfileComplete) {
      success = await viewModel.updateProfile(
        displayName: displayName,
        username: username,
        bio: bio,
        location: location,
      );
    } else {
      success = await viewModel.createOrCompleteProfile(
        displayName: displayName,
        username: username,
        bio: bio,
        location: location,
      );
    }

    if (!mounted || !success) return;

    if (!_isOnboarding) {
      Navigator.pop(context, true);
      return;
    }

    final authProvider = readOptionalProvider<AuthProvider>(context);
    if (authProvider == null) {
      if (Navigator.of(context).canPop()) {
        Navigator.pop(context, true);
      }
      return;
    }

    final musicPreferenceRepository =
        readOptionalProvider<MusicPreferenceRepository>(context) ??
        DependencyInjection.musicPreferenceRepository;
    final listenerProfileRepository =
        readOptionalProvider<ListenerProfileRepository>(context) ??
        DependencyInjection.listenerProfileRepository;

    setState(() {
      _isAdvancingOnboarding = true;
    });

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
      await AppNotifications.showError(e);
    } finally {
      if (mounted) {
        setState(() {
          _isAdvancingOnboarding = false;
        });
      }
    }
  }

  ImageProvider<Object>? _resolveAvatarImage() {
    final remote = _remoteAvatarUrl?.trim();
    if (remote != null &&
        (remote.startsWith('http://') || remote.startsWith('https://'))) {
      return NetworkImage(remote);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel;
    if (viewModel != null) {
      return AnimatedBuilder(
        animation: viewModel,
        builder: (context, _) => _buildScaffold(
          isBusy: viewModel.isBusy || _isPickingImage || _isAdvancingOnboarding,
          isAvatarUploading: viewModel.isAvatarUploading,
        ),
      );
    }
    return _buildScaffold(
      isBusy: _isPickingImage || _isAdvancingOnboarding,
      isAvatarUploading: false,
    );
  }

  Widget _buildScaffold({
    required bool isBusy,
    required bool isAvatarUploading,
  }) {
    final avatarImage = _resolveAvatarImage();
    final trimmedName = _nameController.text.trim();
    final avatarInitial =
        trimmedName.isNotEmpty ? trimmedName[0].toUpperCase() : 'A';

    return PopScope(
      canPop: !_isOnboarding,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    if (_isOnboarding)
                      const SizedBox(width: 48)
                    else
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.primaryText,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    Expanded(
                      child: Text(
                        _isOnboarding ? 'Complete Your Profile' : 'Edit Profile',
                        style: AppTextStyles.heading2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    TextButton(
                      onPressed: isBusy ? null : _handleSaveChanges,
                      child: Text(
                        isBusy
                            ? 'Saving...'
                            : (_isOnboarding ? 'Continue' : 'Save'),
                        style: const TextStyle(
                          color: AppColors.primaryPurple,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.cardBorder, height: 1),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: AppDimensions.screenPadding,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Photo Section
                      Center(
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: AppColors.primaryGradient,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryPink
                                            .withValues(alpha: 0.3),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: GestureDetector(
                                    onTap: isBusy
                                        ? null
                                        : _showChangePhotoBottomSheet,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        CircleAvatar(
                                          radius: 48,
                                          backgroundColor:
                                              AppColors.avatarPlaceholder,
                                          backgroundImage: avatarImage,
                                          onBackgroundImageError:
                                              avatarImage != null
                                                  ? (_, _) {}
                                                  : null,
                                          child: avatarImage == null
                                              ? Text(
                                                  avatarInitial,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 36,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        if (isAvatarUploading)
                                          Container(
                                            width: 96,
                                            height: 96,
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(
                                                alpha: 0.45,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Center(
                                              child: SizedBox(
                                                width: 26,
                                                height: 26,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.5,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: isBusy
                                        ? null
                                        : _showChangePhotoBottomSheet,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: AppColors.primaryGradient,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.background,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap:
                                  isBusy ? null : _showChangePhotoBottomSheet,
                              child: const Text(
                                'Change Profile Photo',
                                style: TextStyle(
                                  color: AppColors.primaryPurple,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Personal Information Fields
                      CustomTextField(
                        controller: _nameController,
                        labelText: 'Full Name',
                        hintText: 'Enter your full name',
                        prefixIcon: const Icon(
                          Icons.person_outline,
                          color: AppColors.secondaryText,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Name cannot be empty'
                            : null,
                      ),
                      const SizedBox(height: 20),

                      CustomTextField(
                        controller: _usernameController,
                        labelText: 'Username',
                        hintText: 'Enter username',
                        prefixIcon: const Icon(
                          Icons.alternate_email,
                          color: AppColors.secondaryText,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Username cannot be empty'
                            : null,
                      ),
                      const SizedBox(height: 20),

                      // Bio with 150 char counter
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bio',
                            style: AppTextStyles.subtitle,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _bioController,
                            maxLength: 150,
                            maxLines: 3,
                            style: AppTextStyles.input,
                            cursorColor: AppColors.primaryPink,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Music lover • Concert explorer',
                              hintStyle: AppTextStyles.hint,
                              filled: true,
                              fillColor: AppColors.searchBackground,
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(bottom: 32),
                                child: Icon(
                                  Icons.chat_bubble_outline,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.inputRadius,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.searchBorder,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.inputRadius,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.searchBorder,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.inputRadius,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                              counterStyle: AppTextStyles.caption,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      CustomTextField(
                        controller: _locationController,
                        labelText: 'Location',
                        hintText: 'Add your location',
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Music Preferences Section
                      const Text(
                        'Music Preferences',
                        style: AppTextStyles.heading3,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Your taste. Your people. Pick all that fit.',
                        style: AppTextStyles.subtitle,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: _availableGenres.map((genre) {
                          final isSelected = _selectedGenres.contains(genre);
                          return PreferenceChip(
                            label: genre,
                            isSelected: isSelected,
                            onTap: () => _toggleGenre(genre),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Bottom Action Area
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                border: const Border(
                  top: BorderSide(color: AppColors.cardBorder),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GradientButton(
                    text: _isOnboarding ? 'Save & Continue' : 'Save Changes',
                    isLoading: isBusy,
                    onPressed: _handleSaveChanges,
                  ),
                  if (!_isOnboarding) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: isBusy ? null : () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
