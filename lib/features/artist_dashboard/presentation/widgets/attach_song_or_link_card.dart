import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';
import 'package:viva/features/community/presentation/widgets/attach_song_bottom_sheet.dart';

/// Card for attaching a song or streaming link on the Project Update screen.
///
/// Displays a cyan music note icon, title, subtitle, and functional `+` icon
/// (or edit/remove actions once an item is attached).
class AttachSongOrLinkCard extends StatelessWidget {
  final AttachedSongOrLink? attachment;
  final VoidCallback onTapAddOrEdit;
  final VoidCallback onRemove;

  const AttachSongOrLinkCard({
    super.key,
    required this.attachment,
    required this.onTapAddOrEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final hasAttachment = attachment != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasAttachment
              ? AppColors.primaryPurple.withValues(alpha: 0.55)
              : AppColors.cardBorder,
        ),
      ),
      child: InkWell(
        onTap: onTapAddOrEdit,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              GestureDetector(
                onTap: onTapAddOrEdit,
                child: const Icon(
                  Icons.music_note_rounded,
                  color: AppColors.accentCyan,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasAttachment
                          ? attachment!.title
                          : 'Attach a song or link',
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasAttachment
                          ? attachment!.displaySubtitle
                          : 'Give fans something to listen to.',
                      style: TextStyle(
                        color: hasAttachment
                            ? AppColors.accentCyan
                            : AppColors.secondaryText,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (hasAttachment) ...[
                IconButton(
                  tooltip: 'Edit attachment',
                  onPressed: onTapAddOrEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.secondaryText,
                    size: 19,
                  ),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
                IconButton(
                  tooltip: 'Remove attachment',
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.primaryPink,
                    size: 19,
                  ),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ] else
                IconButton(
                  tooltip: 'Attach a song or link',
                  onPressed: onTapAddOrEdit,
                  icon: const Icon(
                    Icons.add_rounded,
                    color: AppColors.secondaryText,
                    size: 22,
                  ),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet allowing the artist to either pick a track from their
/// catalog or paste/edit a streaming URL.
class AttachSongOrLinkBottomSheet extends StatefulWidget {
  final AttachedSongOrLink? initialAttachment;
  final ValueChanged<AttachedSongOrLink> onSaved;
  final VoidCallback? onRemoved;

  const AttachSongOrLinkBottomSheet({
    super.key,
    this.initialAttachment,
    required this.onSaved,
    this.onRemoved,
  });

  static Future<void> show(
    BuildContext context, {
    AttachedSongOrLink? initialAttachment,
    required ValueChanged<AttachedSongOrLink> onSaved,
    VoidCallback? onRemoved,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppColors.cardBorder),
      ),
      builder: (sheetContext) {
        return AttachSongOrLinkBottomSheet(
          initialAttachment: initialAttachment,
          onSaved: onSaved,
          onRemoved: onRemoved,
        );
      },
    );
  }

  @override
  State<AttachSongOrLinkBottomSheet> createState() =>
      _AttachSongOrLinkBottomSheetState();
}

class _AttachSongOrLinkBottomSheetState
    extends State<AttachSongOrLinkBottomSheet> {
  final _linkFormKey = GlobalKey<FormState>();
  late int _activeTab; // 0 = Song, 1 = Link
  late final TextEditingController _linkTitleController;
  late final TextEditingController _linkUrlController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAttachment;
    _activeTab = initial?.type == SongOrLinkType.link ? 1 : 0;
    _linkTitleController = TextEditingController(
      text: initial?.type == SongOrLinkType.link ? initial!.title : '',
    );
    _linkUrlController = TextEditingController(
      text: initial?.type == SongOrLinkType.link ? (initial!.url ?? '') : '',
    );
  }

  @override
  void dispose() {
    _linkTitleController.dispose();
    _linkUrlController.dispose();
    super.dispose();
  }

  void _submitLink() {
    if (!(_linkFormKey.currentState?.validate() ?? false)) return;
    final url = _linkUrlController.text.trim();
    final title = _linkTitleController.text.trim().isEmpty
        ? 'Music Link'
        : _linkTitleController.text.trim();
    widget.onSaved(
      AttachedSongOrLink(
        type: SongOrLinkType.link,
        title: title,
        subtitle: url,
        url: url,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Attach a song or link',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Mode Selector
              Row(
                children: [
                  Expanded(
                    child: _ModeTabButton(
                      label: 'Select Song',
                      icon: Icons.music_note_rounded,
                      isSelected: _activeTab == 0,
                      onTap: () => setState(() => _activeTab = 0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeTabButton(
                      label: 'Paste Link',
                      icon: Icons.link_rounded,
                      isSelected: _activeTab == 1,
                      onTap: () => setState(() => _activeTab = 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_activeTab == 0) ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: AttachSongBottomSheet.sampleSongs.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final song = AttachSongBottomSheet.sampleSongs[index];
                      final isSelected =
                          widget.initialAttachment?.type ==
                              SongOrLinkType.song &&
                          widget.initialAttachment?.title == song.title;

                      return InkWell(
                        onTap: () {
                          widget.onSaved(
                            AttachedSongOrLink(
                              type: SongOrLinkType.song,
                              title: song.title,
                              subtitle: '${song.artist} · ${song.duration}',
                              artworkAsset: song.albumArt,
                            ),
                          );
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryPurple.withValues(alpha: 0.2)
                                : AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryPurple
                                  : AppColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  song.albumArt,
                                  width: 42,
                                  height: 42,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 42,
                                      height: 42,
                                      color: AppColors.cardBackground,
                                      child: const Icon(
                                        Icons.music_note,
                                        color: AppColors.accentCyan,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      song.title,
                                      style: const TextStyle(
                                        color: AppColors.primaryText,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${song.artist} · ${song.duration}',
                                      style: const TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: isSelected
                                    ? AppColors.accentCyan
                                    : AppColors.primaryPurple,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else ...[
                Form(
                  key: _linkFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _linkTitleController,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Title (optional)',
                          hintText: 'Neon Bloom Teaser',
                          filled: true,
                          fillColor: AppColors.searchBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.cardBorder),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _linkUrlController,
                        keyboardType: TextInputType.url,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 14,
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Please paste a music link';
                          }
                          if (!trimmed.contains('.') || trimmed.contains(' ')) {
                            return 'Enter a valid URL (e.g. viva.fm/s/neon-bloom)';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: 'Music link *',
                          hintText: 'https://viva.fm/s/neon-bloom',
                          filled: true,
                          fillColor: AppColors.searchBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.cardBorder),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GradientButton(
                        text: 'Attach Link',
                        height: 46,
                        borderRadius: BorderRadius.circular(14),
                        onPressed: _submitLink,
                      ),
                    ],
                  ),
                ),
              ],

              if (widget.initialAttachment != null &&
                  widget.onRemoved != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      widget.onRemoved!();
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.primaryPink,
                      size: 18,
                    ),
                    label: const Text(
                      'Remove Attachment',
                      style: TextStyle(color: AppColors.primaryPink),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeTabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryPurple.withValues(alpha: 0.24)
              : AppColors.searchBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color:
                  isSelected ? AppColors.accentCyan : AppColors.secondaryText,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.primaryText
                      : AppColors.secondaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
