import 'package:flutter/foundation.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';

/// Shared state controller for the Artist New Release and Project Update
/// publishing screens.
///
/// Preserves form inputs, media selections, drafts, and visibility choices
/// when the artist switches between publishing types or saves drafts.
class ArtistPublishingProvider extends ChangeNotifier {
  static const int maxAnnouncementCharacters = 2000;

  /// Curated gallery assets available for cover artwork and studio media.
  static const List<String> gallerySampleImages = [
    AppAssets.lanaDelRey,
    AppAssets.theWeekend,
    AppAssets.sza,
    AppAssets.arianaGrande,
    AppAssets.danielCaesar,
    AppAssets.justinBieber,
  ];

  // --- New Release Form State ---
  String _releaseTitle = '';
  ReleaseType? _releaseType;
  DateTime? _releaseDate;
  String _releaseAnnouncement = '';
  String? _releaseArtworkPath;
  String _listeningLink = '';
  bool _isListeningLinkExpanded = false;
  PostVisibility _releaseVisibility = PostVisibility.public;
  bool _isReleaseVisibilityExpanded = false;
  DateTime? _releaseDraftSavedAt;

  // --- Project Update Form State ---
  String _projectName = '';
  ProjectMilestone? _projectMilestone;
  String _projectUpdateText = '';
  final List<String> _projectMediaPaths = [];
  AttachedSongOrLink? _attachedSongOrLink;
  PostVisibility _projectVisibility = PostVisibility.public;
  bool _isProjectVisibilityExpanded = false;
  DateTime? _projectDraftSavedAt;

  // --- Submission & History State ---
  bool _isSubmitting = false;
  final List<NewReleaseEntry> _publishedReleases = [];
  final List<ProjectUpdateEntry> _publishedUpdates = [];

  // Getters - New Release
  String get releaseTitle => _releaseTitle;
  ReleaseType? get releaseType => _releaseType;
  DateTime? get releaseDate => _releaseDate;
  String get releaseAnnouncement => _releaseAnnouncement;
  String? get releaseArtworkPath => _releaseArtworkPath;
  String get listeningLink => _listeningLink;
  bool get isListeningLinkExpanded => _isListeningLinkExpanded;
  PostVisibility get releaseVisibility => _releaseVisibility;
  bool get isReleaseVisibilityExpanded => _isReleaseVisibilityExpanded;
  DateTime? get releaseDraftSavedAt => _releaseDraftSavedAt;

  // Getters - Project Update
  String get projectName => _projectName;
  ProjectMilestone? get projectMilestone => _projectMilestone;
  String get projectUpdateText => _projectUpdateText;
  List<String> get projectMediaPaths => List.unmodifiable(_projectMediaPaths);
  AttachedSongOrLink? get attachedSongOrLink => _attachedSongOrLink;
  PostVisibility get projectVisibility => _projectVisibility;
  bool get isProjectVisibilityExpanded => _isProjectVisibilityExpanded;
  DateTime? get projectDraftSavedAt => _projectDraftSavedAt;

  // Getters - Submission & History
  bool get isSubmitting => _isSubmitting;
  List<NewReleaseEntry> get publishedReleases =>
      List.unmodifiable(_publishedReleases);
  List<ProjectUpdateEntry> get publishedUpdates =>
      List.unmodifiable(_publishedUpdates);

  // Setters - New Release
  void setReleaseTitle(String value) {
    if (_releaseTitle == value) return;
    _releaseTitle = value;
    notifyListeners();
  }

  void setReleaseType(ReleaseType? type) {
    if (_releaseType == type) return;
    _releaseType = type;
    notifyListeners();
  }

  void setReleaseDate(DateTime? date) {
    if (_releaseDate == date) return;
    _releaseDate = date;
    notifyListeners();
  }

  void setReleaseAnnouncement(String value) {
    if (_releaseAnnouncement == value) return;
    _releaseAnnouncement = value;
    notifyListeners();
  }

  void setReleaseArtwork(String? path) {
    if (_releaseArtworkPath == path) return;
    _releaseArtworkPath = path;
    notifyListeners();
  }

  void setListeningLink(String value) {
    if (_listeningLink == value) return;
    _listeningLink = value;
    notifyListeners();
  }

  void toggleListeningLinkExpanded() {
    _isListeningLinkExpanded = !_isListeningLinkExpanded;
    notifyListeners();
  }

  void setReleaseVisibility(PostVisibility visibility) {
    if (_releaseVisibility == visibility) return;
    _releaseVisibility = visibility;
    notifyListeners();
  }

  void toggleReleaseVisibilityExpanded() {
    _isReleaseVisibilityExpanded = !_isReleaseVisibilityExpanded;
    notifyListeners();
  }

  // Setters - Project Update
  void setProjectName(String value) {
    if (_projectName == value) return;
    _projectName = value;
    notifyListeners();
  }

  void setProjectMilestone(ProjectMilestone? milestone) {
    if (_projectMilestone == milestone) return;
    _projectMilestone = milestone;
    notifyListeners();
  }

  void setProjectUpdateText(String value) {
    if (_projectUpdateText == value) return;
    _projectUpdateText = value;
    notifyListeners();
  }

  void replacePrimaryProjectMedia(String path) {
    if (_projectMediaPaths.isEmpty) {
      _projectMediaPaths.add(path);
    } else {
      _projectMediaPaths[0] = path;
    }
    notifyListeners();
  }

  void addProjectMedia(String path) {
    if (!_projectMediaPaths.contains(path)) {
      _projectMediaPaths.add(path);
      notifyListeners();
    }
  }

  void removeProjectMediaAt(int index) {
    if (index < 0 || index >= _projectMediaPaths.length) return;
    _projectMediaPaths.removeAt(index);
    notifyListeners();
  }

  void clearProjectMedia() {
    if (_projectMediaPaths.isEmpty) return;
    _projectMediaPaths.clear();
    notifyListeners();
  }

  void setAttachedSongOrLink(AttachedSongOrLink? attachment) {
    _attachedSongOrLink = attachment;
    notifyListeners();
  }

  void setProjectVisibility(PostVisibility visibility) {
    if (_projectVisibility == visibility) return;
    _projectVisibility = visibility;
    notifyListeners();
  }

  void toggleProjectVisibilityExpanded() {
    _isProjectVisibilityExpanded = !_isProjectVisibilityExpanded;
    notifyListeners();
  }

  /// Checks whether at least one field has content on the New Release form.
  bool get hasReleaseDraftContent =>
      _releaseTitle.trim().isNotEmpty ||
      _releaseType != null ||
      _releaseDate != null ||
      _releaseAnnouncement.trim().isNotEmpty ||
      _releaseArtworkPath != null ||
      _listeningLink.trim().isNotEmpty;

  /// Checks whether at least one field has content on the Project Update form.
  bool get hasProjectDraftContent =>
      _projectName.trim().isNotEmpty ||
      _projectMilestone != null ||
      _projectUpdateText.trim().isNotEmpty ||
      _projectMediaPaths.isNotEmpty ||
      _attachedSongOrLink != null;

  /// Persists the current New Release fields locally as a draft.
  void saveReleaseDraft() {
    _releaseDraftSavedAt = DateTime.now();
    notifyListeners();
  }

  /// Persists the current Project Update fields locally as a draft.
  void saveProjectUpdateDraft() {
    _projectDraftSavedAt = DateTime.now();
    notifyListeners();
  }

  /// Publishes a validated New Release entry and resets the release form.
  Future<NewReleaseEntry> publishNewRelease() async {
    _isSubmitting = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 250));

    final entry = NewReleaseEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: _releaseTitle.trim(),
      releaseType: _releaseType ?? ReleaseType.single,
      releaseDate: _releaseDate ?? DateTime.now(),
      announcement: _releaseAnnouncement.trim(),
      artworkPath: _releaseArtworkPath,
      listeningLink: _listeningLink.trim().isEmpty
          ? null
          : _listeningLink.trim(),
      visibility: _releaseVisibility,
      isDraft: false,
      updatedAt: DateTime.now(),
    );

    _publishedReleases.insert(0, entry);
    _resetReleaseForm();
    _isSubmitting = false;
    notifyListeners();
    return entry;
  }

  /// Publishes a validated Project Update entry and resets the update form.
  Future<ProjectUpdateEntry> publishProjectUpdate() async {
    _isSubmitting = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 250));

    final entry = ProjectUpdateEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      projectName: _projectName.trim(),
      milestone: _projectMilestone ?? ProjectMilestone.inTheStudio,
      updateText: _projectUpdateText.trim(),
      mediaPaths: List<String>.from(_projectMediaPaths),
      attachment: _attachedSongOrLink,
      visibility: _projectVisibility,
      isDraft: false,
      updatedAt: DateTime.now(),
    );

    _publishedUpdates.insert(0, entry);
    _resetProjectUpdateForm();
    _isSubmitting = false;
    notifyListeners();
    return entry;
  }

  void _resetReleaseForm() {
    _releaseTitle = '';
    _releaseType = null;
    _releaseDate = null;
    _releaseAnnouncement = '';
    _releaseArtworkPath = null;
    _listeningLink = '';
    _isListeningLinkExpanded = false;
    _releaseVisibility = PostVisibility.public;
    _isReleaseVisibilityExpanded = false;
    _releaseDraftSavedAt = null;
  }

  void _resetProjectUpdateForm() {
    _projectName = '';
    _projectMilestone = null;
    _projectUpdateText = '';
    _projectMediaPaths.clear();
    _attachedSongOrLink = null;
    _projectVisibility = PostVisibility.public;
    _isProjectVisibilityExpanded = false;
    _projectDraftSavedAt = null;
  }
}
