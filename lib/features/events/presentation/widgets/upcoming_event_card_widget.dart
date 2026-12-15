import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/events/data/models/event_model.dart';

class UpcomingEventCardWidget extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;
  final bool compactDiscoverStyle;

  const UpcomingEventCardWidget({
    super.key,
    required this.event,
    required this.onTap,
    required this.onBookmarkTap,
    this.compactDiscoverStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                event.eventImage,
                width: compactDiscoverStyle ? 64 : 74,
                height: compactDiscoverStyle ? 64 : 74,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: compactDiscoverStyle ? 64 : 74,
                  height: compactDiscoverStyle ? 64 : 74,
                  color: AppColors.unselectedChip,
                  child: const Icon(Icons.music_note, color: AppColors.secondaryText),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (compactDiscoverStyle) ...[
                    Text(
                      event.eventName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${event.eventDate} • ${event.eventTime}',
                      style: const TextStyle(
                        color: AppColors.primaryPink,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.venue,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ] else ...[
                    Text(
                      '${event.eventDate} • ${event.eventTime}',
                      style: const TextStyle(
                        color: AppColors.primaryPink,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.eventName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.venue,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'From ${EventModel.formatPrice(event.ticketPrice)}',
                      style: const TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (compactDiscoverStyle)
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.unselectedChip,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Icon(
                  Icons.chevron_right,
                  color: AppColors.secondaryText,
                  size: 18,
                ),
              )
            else
              GestureDetector(
                onTap: onBookmarkTap,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.unselectedChip,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: event.isBookmarked
                          ? AppColors.primaryPurple
                          : AppColors.cardBorder,
                    ),
                  ),
                  child: Icon(
                    event.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    size: 18,
                    color: event.isBookmarked
                        ? AppColors.primaryPurple
                        : AppColors.secondaryText,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
