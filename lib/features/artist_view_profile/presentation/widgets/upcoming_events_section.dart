import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/upcoming_event_card.dart';

/// Displays the "Upcoming Events" section heading and a list of [UpcomingEventCard] items.
class UpcomingEventsSection extends StatelessWidget {
  final List<ArtistEventEntity> events;
  final ValueChanged<ArtistEventEntity> onViewEventTap;

  const UpcomingEventsSection({
    super.key,
    required this.events,
    required this.onViewEventTap,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upcoming Events',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: AppDimensions.space12),
          for (int i = 0; i < events.length; i++) ...[
            if (i > 0) const SizedBox(height: AppDimensions.space12),
            UpcomingEventCard(
              event: events[i],
              onViewEventTap: () => onViewEventTap(events[i]),
            ),
          ],
        ],
      ),
    );
  }
}
