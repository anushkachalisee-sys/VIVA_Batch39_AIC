import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/widgets/custom_text_field.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import '../../music_discovery/data/models/artist_item.dart';
import 'providers/artist_profile_provider.dart';

class EditArtistProfileScreen extends StatefulWidget {
  final ArtistItem artist;

  const EditArtistProfileScreen({
    super.key,
    required this.artist,
  });

  @override
  State<EditArtistProfileScreen> createState() => _EditArtistProfileScreenState();
}

class _EditArtistProfileScreenState extends State<EditArtistProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _locationController;
  late final TextEditingController _instagramController;
  late final TextEditingController _youtubeController;
  late final TextEditingController _tiktokController;
  late final TextEditingController _spotifyController;
  late final TextEditingController _websiteController;

  late String _selectedImagePath;
  late String _selectedCoverPath;
  late Set<String> _selectedGenres;

  bool _isInitializedFromBackend = false;

  static const List<String> _availableGenres = [
    'Pop',
    'Alternative',
    'Hip-Hop',
    'R&B',
    'Rock',
    'Indie',
    'Electronic',
    'Nepali',
    'Live Session',
  ];

  static const List<String> _sampleAvatars = [
    AppAssets.theWeekend,
    AppAssets.arianaGrande,
    AppAssets.danielCaesar,
    AppAssets.justinBieber,
    AppAssets.lanaDelRey,
    AppAssets.sza,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.artist.name);
    _usernameController = TextEditingController(text: widget.artist.name.toLowerCase().replaceAll(' ', '_'));
    _bioController = TextEditingController(text: widget.artist.biography);
    _locationController = TextEditingController(text: widget.artist.location);
    _instagramController = TextEditingController(text: 'instagram.com/${widget.artist.name.toLowerCase().replaceAll(' ', '')}');
    _youtubeController = TextEditingController(text: 'youtube.com/@${widget.artist.name.toLowerCase().replaceAll(' ', '')}');
    _tiktokController = TextEditingController(text: 'tiktok.com/@${widget.artist.name.toLowerCase().replaceAll(' ', '')}');
    _spotifyController = TextEditingController(text: 'spotify.com/artist/${widget.artist.name.toLowerCase().replaceAll(' ', '')}');
    _websiteController = TextEditingController(text: 'https://${widget.artist.name.toLowerCase().replaceAll(' ', '')}.com');

    _selectedImagePath = widget.artist.imagePath;
    _selectedCoverPath = widget.artist.imagePath;
    _selectedGenres = Set<String>.from(widget.artist.additionalGenres);

    // Add listeners for live profile preview updates
    _nameController.addListener(() => setState(() {}));
    _bioController.addListener(() => setState(() {}));
    _locationController.addListener(() => setState(() {}));

    // Fetch authenticated artist profile from backend
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ArtistProfileProvider>().fetchArtistProfile();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _instagramController.dispose();
    _youtubeController.dispose();
    _tiktokController.dispose();
    _spotifyController.dispose();
    _websiteController.dispose();
    super.dispose();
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

  void _showImagePicker(bool isCover) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isCover ? 'Change Cover Photo' : 'Change Profile Photo',
                    style: AppTextStyles.heading3,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.secondaryText),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Select from sample artist photos:',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _sampleAvatars.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final path = _sampleAvatars[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isCover) {
                            _selectedCoverPath = path;
                          } else {
                            _selectedImagePath = path;
                          }
                        });
                        Navigator.pop(context);
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(isCover ? 12 : 40),
                        child: Image.asset(
                          path,
                          width: isCover ? 100 : 80,
                          height: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: isError ? AppColors.error : AppColors.primaryPurple),
        ),
      ),
    );
  }

  Future<void> _handleSaveChanges() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = context.read<ArtistProfileProvider>();
    if (provider.isSaving) return;

    final displayName = _nameController.text.trim();

    final rawUsername = _usernameController.text.trim();
    final username = rawUsername.isNotEmpty ? rawUsername : null;
    final clearUsername = rawUsername.isEmpty;

    final rawBio = _bioController.text.trim();
    final bio = rawBio.isNotEmpty ? rawBio : null;
    final clearBio = rawBio.isEmpty;

    final rawLocation = _locationController.text.trim();
    final location = rawLocation.isNotEmpty ? rawLocation : null;
    final clearLocation = rawLocation.isEmpty;

    final stageName = displayName;

    final genre = _selectedGenres.isNotEmpty
        ? _selectedGenres.first
        : widget.artist.genre;
    final additionalGenres = _selectedGenres
        .where((g) => g != genre)
        .toList();

    final socialLinks = <String, dynamic>{
      if (_instagramController.text.trim().isNotEmpty)
        'instagram': _instagramController.text.trim(),
      if (_youtubeController.text.trim().isNotEmpty)
        'youtube': _youtubeController.text.trim(),
      if (_tiktokController.text.trim().isNotEmpty)
        'tiktok': _tiktokController.text.trim(),
      if (_spotifyController.text.trim().isNotEmpty)
        'spotify': _spotifyController.text.trim(),
      if (_websiteController.text.trim().isNotEmpty)
        'website': _websiteController.text.trim(),
    };

    final photoUrl = (!_selectedImagePath.startsWith('assets/')) ? _selectedImagePath : provider.artistProfile?.photoUrl;
    final coverUrl = (!_selectedCoverPath.startsWith('assets/')) ? _selectedCoverPath : provider.artistProfile?.coverUrl;

    final success = await provider.updateArtistProfile(
      displayName: displayName,
      username: username,
      clearUsername: clearUsername,
      bio: bio,
      clearBio: clearBio,
      location: location,
      clearLocation: clearLocation,
      photoUrl: photoUrl,
      stageName: stageName,
      genre: genre,
      additionalGenres: additionalGenres,
      socialLinks: socialLinks,
      coverUrl: coverUrl,
    );

    if (!mounted) return;

    if (success) {
      _showSnackBar(provider.successMessage ?? 'Artist profile updated successfully!');
      Navigator.pop(context, provider.artistProfile);
    } else {
      _showSnackBar(provider.errorMessage ?? 'Failed to update artist profile.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final artistProvider = context.watch<ArtistProfileProvider>();

    // Populate controllers once from backend profile data if available and not yet initialized
    if (artistProvider.artistProfile != null && !_isInitializedFromBackend) {
      final profile = artistProvider.artistProfile!;
      if (profile.displayName.isNotEmpty) {
        _nameController.text = profile.displayName;
      }
      if (profile.username != null && profile.username!.isNotEmpty) {
        _usernameController.text = profile.username!;
      }
      if (profile.bio != null && profile.bio!.isNotEmpty) {
        _bioController.text = profile.bio!;
      }
      if (profile.location != null && profile.location!.isNotEmpty) {
        _locationController.text = profile.location!;
      }
      if (profile.photoUrl != null && profile.photoUrl!.isNotEmpty && !profile.photoUrl!.startsWith('assets/')) {
        _selectedImagePath = profile.photoUrl!;
      }
      if (profile.coverUrl != null && profile.coverUrl!.isNotEmpty && !profile.coverUrl!.startsWith('assets/')) {
        _selectedCoverPath = profile.coverUrl!;
      }
      if (profile.additionalGenres.isNotEmpty || profile.genre != null) {
        final genresSet = <String>{};
        if (profile.genre != null && profile.genre!.isNotEmpty) {
          genresSet.add(profile.genre!);
        }
        genresSet.addAll(profile.additionalGenres);
        _selectedGenres = genresSet;
      }
      if (profile.socialLinks.isNotEmpty) {
        if (profile.socialLinks['instagram'] != null) {
          _instagramController.text = profile.socialLinks['instagram'].toString();
        }
        if (profile.socialLinks['youtube'] != null) {
          _youtubeController.text = profile.socialLinks['youtube'].toString();
        }
        if (profile.socialLinks['tiktok'] != null) {
          _tiktokController.text = profile.socialLinks['tiktok'].toString();
        }
        if (profile.socialLinks['spotify'] != null) {
          _spotifyController.text = profile.socialLinks['spotify'].toString();
        }
        if (profile.socialLinks['website'] != null) {
          _websiteController.text = profile.socialLinks['website'].toString();
        }
      }
      _isInitializedFromBackend = true;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
                      onPressed: artistProvider.isSaving ? null : () => Navigator.pop(context),
                    ),
                  ),
                  const Text(
                    'Edit Artist Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: artistProvider.isSaving ? null : _handleSaveChanges,
                    child: artistProvider.isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentCyan),
                          )
                        : const Text(
                            'Save',
                            style: TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // E. Profile Preview Section
                      const Text(
                        'Live Profile Preview',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                  child: _selectedCoverPath.startsWith('assets/')
                                      ? Image.asset(
                                          _selectedCoverPath,
                                          height: 100,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Container(
                                            height: 100,
                                            color: AppColors.surface,
                                          ),
                                        )
                                      : Image.network(
                                          _selectedCoverPath,
                                          height: 100,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Image.asset(
                                            AppAssets.theWeekend,
                                            height: 100,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                ),
                                Positioned(
                                  bottom: 8,
                                  left: 12,
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundImage: _selectedImagePath.startsWith('assets/')
                                            ? AssetImage(_selectedImagePath) as ImageProvider
                                            : NetworkImage(_selectedImagePath),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _nameController.text.isEmpty ? 'Artist Name' : _nameController.text,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            _locationController.text.isEmpty ? 'Location' : _locationController.text,
                                            style: const TextStyle(
                                              color: AppColors.accentCyan,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // A. Profile Images Section
                      const Text(
                        'Profile Images',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showImagePicker(false),
                              icon: const Icon(Icons.person_outline, size: 16),
                              label: const Text('Change Avatar'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showImagePicker(true),
                              icon: const Icon(Icons.image_outlined, size: 16),
                              label: const Text('Change Cover'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // B. Basic Information Section
                      const Text(
                        'Basic Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _nameController,
                        labelText: 'Artist Display Name',
                        hintText: 'Enter artist name',
                        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter display name' : null,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _usernameController,
                        labelText: 'Username',
                        hintText: 'Enter username',
                        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter username' : null,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _locationController,
                        labelText: 'Location',
                        hintText: 'e.g. Los Angeles, CA',
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _bioController,
                        labelText: 'Artist Bio',
                        hintText: 'Write a short artist bio...',
                        maxLines: 3,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter bio' : null,
                      ),
                      const SizedBox(height: 24),

                      // C. Music Identity Section
                      const Text(
                        'Music Identity &Genres',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Select genres that match your sound (multiple allowed):',
                        style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _availableGenres.map((genre) {
                          final isSelected = _selectedGenres.contains(genre);
                          return GestureDetector(
                            onTap: () => _toggleGenre(genre),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: isSelected ? AppColors.primaryGradient : null,
                                color: isSelected ? null : AppColors.unselectedChip,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? Colors.transparent : AppColors.unselectedChipBorder,
                                ),
                              ),
                              child: Text(
                                genre,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.secondaryText,
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      // D. Social Media Links Section
                      const Text(
                        'Social Media & Links',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _instagramController,
                        labelText: 'Instagram',
                        hintText: 'instagram.com/artist',
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _youtubeController,
                        labelText: 'YouTube',
                        hintText: 'youtube.com/@artist',
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _tiktokController,
                        labelText: 'TikTok',
                        hintText: 'tiktok.com/@artist',
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _spotifyController,
                        labelText: 'Spotify',
                        hintText: 'spotify.com/artist/id',
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _websiteController,
                        labelText: 'Official Website',
                        hintText: 'https://artist.com',
                      ),
                      const SizedBox(height: 30),

                      // Save & Cancel Actions
                      GradientButton(
                        text: 'Save Changes',
                        isLoading: artistProvider.isSaving,
                        onPressed: artistProvider.isSaving ? null : _handleSaveChanges,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: artistProvider.isSaving ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.secondaryText,
                          minimumSize: const Size.fromHeight(48),
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
