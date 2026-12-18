import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';
import 'package:viva/features/artist_dashboard/presentation/pages/new_release_screen.dart';
import 'package:viva/features/artist_dashboard/presentation/providers/artist_publishing_provider.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/attach_song_or_link_card.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/expandable_publishing_cards.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_bottom_bar.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_form_fields.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_header.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_media_card.dart';

/// Artist Screen 2: Project Update publishing screen.
///
/// Allows verified artists to share work-in-progress updates (project name,
/// milestone, update text), attach studio photos, link a song or streaming URL,
/// choose post visibility, save a draft, or publish to their community.
class ProjectUpdateScreen extends StatefulWidget {
  const ProjectUpdateScreen({super.key});

  @override
  State<ProjectUpdateScreen> createState() => _ProjectUpdateScreenState();
}

class _ProjectUpdateScreenState extends State<ProjectUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _projectNameController;
  late final TextEditingController _updateController;

  ArtistPublishingProvider? _localFallbackProvider;
  late ArtistPublishingProvider _provider;
  bool _isProviderBound = false;

  @override
  void initState() {
    super.initState();
    _projectNameController = TextEditingController();
    _updateController = TextEditingController();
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

    _projectNameController.text = _provider.projectName;
    _updateController.text = _provider.projectUpdateText;
    _isProviderBound = true;
  }

  @override
  void dispose() {
    _projectNameController.dispose();
    _updateController.dispose();
    _localFallbackProvider?.dispose();
    super.dispose();
  }

  void _handleBack() {
    FocusScope.of(context).unfocus();
    Navigator.maybePop(context);
  }

  void _handlePublishingTypeSelected(ArtistPublishingType type) {
    if (type == ArtistPublishingType.projectUpdate) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: AppRoutes.newRelease),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const NewReleaseScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 160),
      ),
    );
  }

  void _openMediaPicker() {
    FocusScope.of(context).unfocus();
    PublishingMediaPickerSheet.show(
      context,
      title: 'Project media',
      subtitle: 'Upload or replace behind-the-scenes photos from your gallery:',
      selectedPaths: _provider.projectMediaPaths,
      allowMultiple: true,
      onImageSelected: (path) {
        if (_provider.projectMediaPaths.isEmpty) {
          _provider.addProjectMedia(path);
          AppNotifications.showSuccess('Project photo attached.');
        } else if (!_provider.projectMediaPaths.contains(path)) {
          _provider.addProjectMedia(path);
          AppNotifications.showSuccess('Additional project photo attached.');
        } else {
          _provider.replacePrimaryProjectMedia(path);
          AppNotifications.showSuccess('Project photo updated.');
        }
      },
      onClearMedia: () {
        _provider.clearProjectMedia();
        AppNotifications.showInfo('Project photos removed.');
      },
    );
  }

  void _openSongOrLinkPicker() {
    FocusScope.of(context).unfocus();
    AttachSongOrLinkBottomSheet.show(
      context,
      initialAttachment: _provider.attachedSongOrLink,
      onSaved: (attachment) {
        _provider.setAttachedSongOrLink(attachment);
        AppNotifications.showSuccess('Attached "${attachment.title}".');
      },
      onRemoved: () {
        _provider.setAttachedSongOrLink(null);
        AppNotifications.showInfo('Attachment removed.');
      },
    );
  }

  void _handleSaveDraft() {
    FocusScope.of(context).unfocus();
    _provider.saveProjectUpdateDraft();
    AppNotifications.showSuccess('Project update draft saved.');
  }

  Future<void> _handlePublish() async {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      await AppNotifications.showError(
        'Please complete all required project update fields.',
      );
      return;
    }

    final entry = await _provider.publishProjectUpdate();
    if (!mounted) return;

    _projectNameController.clear();
    _updateController.clear();

    await AppNotifications.showSuccess(
      'Project update for ${entry.projectName} published!',
    );
    if (!mounted) return;

    if (Navigator.canPop(context)) {
      Navigator.pop(context, entry);
    }
  }

  String _mediaSubtitle(int count) {
    if (count == 0) return '0 photos attached · optional';
    if (count == 1) return '1 photo attached · optional';
    return '$count photos attached · optional';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        final mediaPaths = _provider.projectMediaPaths;
        final previewPath = mediaPaths.isNotEmpty ? mediaPaths.first : null;

        return PublishingScaffold(
          header: PublishingHeader(
            title: 'Project Update',
            selectedType: ArtistPublishingType.projectUpdate,
            onBack: _handleBack,
            onTypeSelected: _handlePublishingTypeSelected,
          ),
          body: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_provider.projectDraftSavedAt != null) ...[
                  const PublishingDraftBanner(),
                  const SizedBox(height: 12),
                ],

                // C1. Project Name (required)
                PublishingTextField(
                  label: 'Project name',
                  hintText: 'Neon Bloom EP',
                  controller: _projectNameController,
                  onChanged: _provider.setProjectName,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Project name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // C2. Milestone (required)
                PublishingDropdownField<ProjectMilestone>(
                  label: 'Milestone',
                  hintText: 'In the studio',
                  value: _provider.projectMilestone,
                  items: ProjectMilestone.values,
                  itemLabel: (milestone) => milestone.label,
                  onChanged: _provider.setProjectMilestone,
                  validator: (value) {
                    if (value == null) {
                      return 'Milestone is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // C3. Update (required, max 2,000 chars, live counter)
                PublishingMultilineField(
                  label: 'Update',
                  hintText:
                      "We finished the first round of vocals for Neon Bloom. I can't wait to share what these songs are becoming.",
                  controller: _updateController,
                  maxLength: ArtistPublishingProvider.maxAnnouncementCharacters,
                  onChanged: _provider.setProjectUpdateText,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Project update details are required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // D. Project Media Upload
                PublishingMediaCard(
                  title: 'Project media',
                  subtitle: _mediaSubtitle(mediaPaths.length),
                  previewImagePath: previewPath,
                  attachedImages: mediaPaths,
                  allowMultiple: true,
                  uploadLabel: 'Upload photo',
                  replaceLabel: 'Replace photo',
                  onPickOrReplace: _openMediaPicker,
                  onRemoveAt: (index) {
                    _provider.removeProjectMediaAt(index);
                    AppNotifications.showInfo('Photo removed.');
                  },
                ),
                const SizedBox(height: 12),

                // E. Attach a Song or Link
                AttachSongOrLinkCard(
                  attachment: _provider.attachedSongOrLink,
                  onTapAddOrEdit: _openSongOrLinkPicker,
                  onRemove: () {
                    _provider.setAttachedSongOrLink(null);
                    AppNotifications.showInfo('Attachment removed.');
                  },
                ),
                const SizedBox(height: 12),

                // F. Public Post / Visibility (expandable)
                ExpandableVisibilityCard(
                  selectedVisibility: _provider.projectVisibility,
                  isExpanded: _provider.isProjectVisibilityExpanded,
                  onToggleExpanded: _provider.toggleProjectVisibilityExpanded,
                  onVisibilitySelected: _provider.setProjectVisibility,
                ),
              ],
            ),
          ),
          bottomBar: PublishingBottomBar(
            publishLabel: 'Publish Update',
            isSubmitting: _provider.isSubmitting,
            onSaveDraft: _handleSaveDraft,
            onPublish: _handlePublish,
          ),
        );
      },
    );
  }
}
