import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/presentation/providers/artist_event_provider.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';

/// Event Preview Screen for Artists (US38).
/// Displays fan preview of the configured event with artwork, date badge,
/// category, title, date/time, venue, description, ticket price, and action buttons
/// (Edit Event, Get Tickets, Publish Event).
class EventPreviewScreen extends StatelessWidget {
  const EventPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ArtistEventProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Positioned(
                top: -90,
                left: 0,
                right: 0,
                height: 320,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.3),
                        radius: 0.95,
                        colors: [
                          AppColors.primaryPurple.withValues(alpha: 0.24),
                          AppColors.background.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 20, 10),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Event Preview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryPurple.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.6)),
                            ),
                            child: const Text(
                              'ARTIST',
                              style: TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Sub-header / Fan preview info & status badge
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.visibility, color: AppColors.accentCyan, size: 16),
                              SizedBox(width: 6),
                              Text(
                                '02 FAN PREVIEW',
                                style: TextStyle(
                                  color: AppColors.accentCyan,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Text(
                              provider.isPublished ? 'Published' : 'Not published',
                              style: TextStyle(
                                color: provider.isPublished ? AppColors.accentCyan : AppColors.secondaryText,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'See how your event will look to fans.',
                          style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Body content preview card
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Event Cover & Date Badge card
                            SizedBox(
                              height: 220,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.cardBorder),
                                    color: AppColors.cardBackground,
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: provider.coverImagePath != null
                                            ? Image.asset(
                                                provider.coverImagePath!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (c, e, s) => Container(color: AppColors.searchBackground),
                                              )
                                            : Container(color: AppColors.searchBackground),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        right: 0,
                                        height: 80,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.transparent,
                                                Colors.black.withValues(alpha: 0.8),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 14,
                                        right: 14,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: AppColors.cardBackground.withValues(alpha: 0.9),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: AppColors.cardBorder),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                provider.eventDate.day.toString(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'][provider.eventDate.month - 1],
                                                style: const TextStyle(
                                                  color: AppColors.accentCyan,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Event Type Eyebrow
                            Text(
                              provider.eventType.toUpperCase() == 'CONCERT' ? 'LIVE CONCERT' : provider.eventType.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Event Title
                            Text(
                              provider.eventTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Date & Time Card
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.calendar_today_rounded, color: AppColors.accentCyan, size: 20),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Date & time',
                                          style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${provider.formattedDate} • ${provider.formattedStartTime}–${provider.formattedEndTime} (NPT)',
                                          style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Venue Card
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.location_on_rounded, color: AppColors.accentCyan, size: 20),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Venue',
                                          style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          provider.venue,
                                          style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // About the event
                            const Text(
                              'About the event',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              provider.description,
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Ticket Price & Get Tickets Button Card
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Tickets from',
                                          style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          provider.ticketType == 'Free' ? 'Free' : EventModel.formatPrice(provider.ticketPrice),
                                          style: const TextStyle(
                                            color: AppColors.accentCyan,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    width: 130,
                                    height: 44,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        AppNotifications.showInfo('Opening booking link: ${provider.bookingUrl}');
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.searchBackground,
                                        foregroundColor: Colors.white,
                                        side: const BorderSide(color: AppColors.cardBorder),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                      ),
                                      child: const Text(
                                        'Get tickets',
                                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Bottom Action Bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        border: Border(
                          top: BorderSide(
                            color: AppColors.cardBorder.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.cardBackground,
                                  foregroundColor: AppColors.primaryText,
                                  side: const BorderSide(color: AppColors.cardBorder),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Edit Event',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GradientButton(
                              text: 'Publish Event',
                              height: 48,
                              isLoading: provider.isSubmitting,
                              onPressed: () async {
                                final publishedEvent =
                                    await provider.publishEvent();
                                if (!context.mounted) return;
                                if (publishedEvent == null) {
                                  await AppNotifications.showError(
                                    provider.errorMessage ??
                                        'Failed to publish event. Please try again.',
                                  );
                                  return;
                                }
                                try {
                                  context
                                      .read<EventProvider>()
                                      .upsertPublishedEvent(publishedEvent);
                                } on ProviderNotFoundException catch (_) {
                                  // Widget tests may mount EventPreviewScreen without EventProvider.
                                }
                                await AppNotifications.showSuccess(
                                  '${publishedEvent.eventName} successfully published!',
                                );
                                if (!context.mounted) return;
                                Navigator.popUntil(
                                  context,
                                  (route) =>
                                      route.isFirst ||
                                      route.settings.name ==
                                          AppRoutes.artistLogin,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
