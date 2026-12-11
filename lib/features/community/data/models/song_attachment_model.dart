class SongAttachmentModel {
  final String title;
  final String artist;
  final String albumArt;
  final String? duration;

  const SongAttachmentModel({
    required this.title,
    required this.artist,
    required this.albumArt,
    this.duration,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'artist': artist,
        'albumArt': albumArt,
        'duration': duration,
      };

  factory SongAttachmentModel.fromJson(Map<String, dynamic> json) =>
      SongAttachmentModel(
        title: json['title'] ?? '',
        artist: json['artist'] ?? '',
        albumArt: json['albumArt'] ?? '',
        duration: json['duration'],
      );
}
