import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/community/data/models/song_attachment_model.dart';

class AttachSongBottomSheet extends StatelessWidget {
  final Function(SongAttachmentModel) onSongSelected;

  const AttachSongBottomSheet({super.key, required this.onSongSelected});

  static const List<SongAttachmentModel> sampleSongs = [
    SongAttachmentModel(
      title: 'Midnight Dreams',
      artist: 'Luna Rae',
      albumArt: AppAssets.lanaDelRey,
      duration: '3:45',
    ),
    SongAttachmentModel(
      title: 'Snooze',
      artist: 'SZA',
      albumArt: AppAssets.sza,
      duration: '3:21',
    ),
    SongAttachmentModel(
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      albumArt: AppAssets.theWeekend,
      duration: '3:20',
    ),
    SongAttachmentModel(
      title: 'Positions',
      artist: 'Ariana Grande',
      albumArt: AppAssets.arianaGrande,
      duration: '2:52',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Attach a Song',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Select a track to start the conversation with your music community.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: ListView.builder(
              itemCount: sampleSongs.length,
              itemBuilder: (context, index) {
                final song = sampleSongs[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        song.albumArt,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      song.artist,
                      style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        onSongSelected(song);
                        Navigator.pop(context);
                      },
                      child: const Text('Attach', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
