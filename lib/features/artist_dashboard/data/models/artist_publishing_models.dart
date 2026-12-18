/// Publishing types available to VIVA artists.
enum ArtistPublishingType {
  newRelease('New Release'),
  projectUpdate('Project Update');

  final String label;
  const ArtistPublishingType(this.label);
}

/// Supported music release formats for the New Release screen.
enum ReleaseType {
  single('Single'),
  ep('EP'),
  album('Album');

  final String label;
  const ReleaseType(this.label);
}

/// Supported production milestones for the Project Update screen.
enum ProjectMilestone {
  inTheStudio('In the studio'),
  recording('Recording'),
  production('Production'),
  mixing('Mixing'),
  mastering('Mastering'),
  completed('Completed');

  final String label;
  const ProjectMilestone(this.label);
}

/// Audience visibility presets for artist posts.
enum PostVisibility {
  public(
    title: 'Public post',
    subtitle: 'Visible to followers and anyone on VIVA.',
  ),
  followersOnly(
    title: 'Followers only',
    subtitle: 'Visible only to artists who follow you on VIVA.',
  ),
  communityMembers(
    title: 'Community members',
    subtitle: 'Exclusive to members of your VIVA community.',
  );

  final String title;
  final String subtitle;

  const PostVisibility({
    required this.title,
    required this.subtitle,
  });
}

/// Kind of audio attachment on a Project Update post.
enum SongOrLinkType {
  song,
  link,
}

/// Represents a song from the artist catalog or a custom streaming URL
/// attached to a Project Update.
class AttachedSongOrLink {
  final SongOrLinkType type;
  final String title;
  final String subtitle;
  final String? url;
  final String? artworkAsset;

  const AttachedSongOrLink({
    required this.type,
    required this.title,
    required this.subtitle,
    this.url,
    this.artworkAsset,
  });

  String get displaySubtitle {
    if (type == SongOrLinkType.link && url != null && url!.isNotEmpty) {
      return url!;
    }
    return subtitle;
  }
}

/// Immutable snapshot of a published or drafted New Release post.
class NewReleaseEntry {
  final String id;
  final String title;
  final ReleaseType releaseType;
  final DateTime releaseDate;
  final String announcement;
  final String? artworkPath;
  final String? listeningLink;
  final PostVisibility visibility;
  final bool isDraft;
  final DateTime updatedAt;

  const NewReleaseEntry({
    required this.id,
    required this.title,
    required this.releaseType,
    required this.releaseDate,
    required this.announcement,
    this.artworkPath,
    this.listeningLink,
    required this.visibility,
    required this.isDraft,
    required this.updatedAt,
  });
}

/// Immutable snapshot of a published or drafted Project Update post.
class ProjectUpdateEntry {
  final String id;
  final String projectName;
  final ProjectMilestone milestone;
  final String updateText;
  final List<String> mediaPaths;
  final AttachedSongOrLink? attachment;
  final PostVisibility visibility;
  final bool isDraft;
  final DateTime updatedAt;

  const ProjectUpdateEntry({
    required this.id,
    required this.projectName,
    required this.milestone,
    required this.updateText,
    required this.mediaPaths,
    this.attachment,
    required this.visibility,
    required this.isDraft,
    required this.updatedAt,
  });
}
