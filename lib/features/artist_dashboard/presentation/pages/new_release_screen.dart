import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/project_update_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/providers/artist_publishing_provider.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/expandable_publishing_cards.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_bottom_bar.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_form_fields.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_header.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_media_card.dart';

/// Artist Screen 1: New Release publishing screen.
///
/// Allows verified artists to upload square release artwork, configure
/// release metadata (title, type, release date, announcement), attach a
/// streaming/pre-save link, choose post visibility, save a draft, or publish.
class NewReleaseScreen extends StatefulWidget {
  const NewReleaseScreen({super.key});

  @override
  State<NewReleaseScreen> createState() => _NewReleaseScreenState();
}

class _NewReleaseScreenState extends State<NewReleaseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _announcementController;
  late final TextEditingController _listeningLinkController;

  ArtistPublishingProvider? _localFallbackProvider;
  late ArtistPublishingProvider _provider;
  bool _isProviderBound = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _announcementController = TextEditingController();
    _listeningLinkController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isProviderBound) return;

    try {
      _provider = context.read<ArtistPublishingProvider>();
    } on ProviderNotFoundException {
      _provider = _localFallbackProvider ??= ArtistPublishingProvider();
    }

    _titleController.text = _provider.releaseTitle;
    _announcementController.text = _provider.releaseAnnouncement;
    _listeningLinkController.text = _provider.listeningLink;
    _isProviderBound = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _announcementController.dispose();
    _listeningLinkController.dispose();
    _localFallbackProvider?.dispose();
    super.dispose();
  }

  void _handleBack() {
    FocusScope.of(context).unfocus();
    Navigator.maybePop(context);
  }

  void _handlePublishingTypeSelected(ArtistPublishingType type) {
    if (type == ArtistPublishingType.newRelease) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: AppRoutes.projectUpdate),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const ProjectUpdateScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 160),
      ),
    );
  }

  void _openArtworkPicker() {
    FocusScope.of(context).unfocus();
    PublishingMediaPickerSheet.show(
      context,
      title: 'Release artwork',
      subtitle: 'Choose a square cover image (JPG or PNG) from your gallery:',
      selectedPath: _provider.releaseArtworkPath,
      onImageSelected: (path) {
        _provider.setReleaseArtwork(path);
        AppNotifications.showSuccess('Release artwork updated.');
      },
      onClearMedia: () {
        _provider.setReleaseArtwork(null);
        AppNotifications.showInfo('Release artwork removed.');
      },
    );
  }

  void _handleSaveDraft() {
    FocusScope.of(context).unfocus();
    _provider.saveReleaseDraft();
    AppNotifications.showSuccess('New release draft saved.');
  }

  Future<void> _handlePublish() async {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      await AppNotifications.showError(
        'Please complete all required release fields.',
      );
      return;
    }

    final entry = await _provider.publishNewRelease();
    if (!mounted) return;

    _titleController.clear();
    _announcementController.clear();
    _listeningLinkController.clear();

    await AppNotifications.showSuccess(
      '${entry.title} published to your community!',
    );
    if (!mounted) return;

    if (Navigator.canPop(context)) {
      Navigator.pop(context, entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return PublishingScaffold(
          header: PublishingHeader(
            title: 'New Release',
            selectedType: ArtistPublishingType.newRelease,
            onBack: _handleBack,
            onTypeSelected: _handlePublishingTypeSelected,
          ),
          body: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_provider.releaseDraftSavedAt != null) ...[
                  const PublishingDraftBanner(),
                  const SizedBox(height: 12),
                ],

                // C. Release Artwork Upload
                PublishingMediaCard(
                  title: 'Release artwork',
                  subtitle: 'Square cover · JPG or PNG',
                  previewImagePath: _provider.releaseArtworkPath,
                  uploadLabel: 'Upload cover',
                  replaceLabel: 'Replace cover',
                  onPickOrReplace: _openArtworkPicker,
                ),
                const SizedBox(height: 18),

                // D1. Release Title (required)
                PublishingTextField(
                  label: 'Release title',
                  hintText: 'Midnight Dreams',
                  controller: _titleController,
                  onChanged: _provider.setReleaseTitle,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Release title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // D2 & D3. Release Type & Release Date (2-column responsive row)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useVertical = constraints.maxWidth < 300;
                    final typeField = PublishingDropdownField<ReleaseType>(
                      label: 'Release type',
                      hintText: 'Single',
                      value: _provider.releaseType,
                      items: ReleaseType.values,
                      itemLabel: (type) => type.label,
                      onChanged: _provider.setReleaseType,
                      validator: (value) {
                        if (value == null) {
                          return 'Select a type';
                        }
                        return null;
                      },
                    );
                    final dateField = PublishingDateField(
                      label: 'Release date',
                      hintText: '24 Oct 2026',
                      value: _provider.releaseDate,
                      onDateSelected: _provider.setReleaseDate,
                      validator: (value) {
                        if (value == null) {
                          return 'Select a date';
                        }
                        return null;
                      },
                    );

                    if (useVertical) {
                      return Column(
                        children: [
                          typeField,
                          const SizedBox(height: 14),
                          dateField,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: typeField),
                        const SizedBox(width: 12),
                        Expanded(child: dateField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),

                // D4. Announcement (required, max 2,000 chars, live counter)
                PublishingMultilineField(
                  label: 'Announcement',
                  hintText:
                      'Midnight Dreams drops on 24 October. This one is for the late-night overthinkers.',
                  controller: _announcementController,
                  maxLength: ArtistPublishingProvider.maxAnnouncementCharacters,
                  onChanged: _provider.setReleaseAnnouncement,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Announcement is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // E. Listening Link (expandable)
                ExpandableListeningLinkCard(
                  controller: _listeningLinkController,
                  isExpanded: _provider.isListeningLinkExpanded,
                  onToggleExpanded: _provider.toggleListeningLinkExpanded,
                  onChanged: _provider.setListeningLink,
                  onClear: () {
                    _listeningLinkController.clear();
                    _provider.setListeningLink('');
                  },
                ),
                const SizedBox(height: 12),

                // F. Public Post / Visibility (expandable)
                ExpandableVisibilityCard(
                  selectedVisibility: _provider.releaseVisibility,
                  isExpanded: _provider.isReleaseVisibilityExpanded,
                  onToggleExpanded: _provider.toggleReleaseVisibilityExpanded,
                  onVisibilitySelected: _provider.setReleaseVisibility,
                ),
              ],
            ),
          ),
          bottomBar: PublishingBottomBar(
            publishLabel: 'Publish Release',
            isSubmitting: _provider.isSubmitting,
            onSaveDraft: _handleSaveDraft,
            onPublish: _handlePublish,
          ),
        );
      },
    );
  }
}
