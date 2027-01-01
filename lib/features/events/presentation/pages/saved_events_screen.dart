import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/events/presentation/pages/event_detail_screen.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/events/presentation/widgets/events_top_bar.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';

/// Screen implementing US45 – Saved Events (VIVA).
///
/// Features:
/// - Screen 2: Saved Events with bookmarked items, sorting filter (`[v By date]`), and bookmark toggles.
/// - Screen 3: Successfully removed snackbar with Undo action restoring the event.
/// - Screen 4: Empty state with centered bookmark icon, "No saved events yet" message, and "Explore events" button.
class SavedEventsScreen extends StatefulWidget {
  const SavedEventsScreen({super.key});

  @override
  State<SavedEventsScreen> createState() => _SavedEventsScreenState();
}

class _SavedEventsScreenState extends State<SavedEventsScreen> {
  final int _currentNavIndex = 2; // Events index
  String _sortBy = 'By date'; // 'By date', 'By name', 'Price'

  @override
  Widget build(BuildContext context) {
    final eventProvider = Provider.of<EventProvider>(context);
    final savedEvents =
        eventProvider.events.where((e) => e.isBookmarked).toList();

    // Sort saved events
    if (_sortBy == 'By name') {
      savedEvents.sort((a, b) => a.eventName.compareTo(b.eventName));
    } else if (_sortBy == 'Price') {
      savedEvents.sort((a, b) => a.ticketPrice.compareTo(b.ticketPrice));
    } else {
      savedEvents.sort((a, b) => a.sortableDate.compareTo(b.sortableDate));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
              child: EventsTopBar(
                onBackPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pushReplacementNamed(
                        context, AppRoutes.upcomingEvents);
                  }
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saved events',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Keep track of shows you want to see.',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        if (savedEvents.isNotEmpty)
                          PopupMenuButton<String>(
                            initialValue: _sortBy,
                            onSelected: (val) {
                              setState(() {
                                _sortBy = val;
                              });
                            },
                            color: AppColors.cardBackground,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side:
                                  const BorderSide(color: AppColors.cardBorder),
                            ),
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'By date',
                                child: Text('By date',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 13)),
                              ),
                              const PopupMenuItem(
                                value: 'By name',
                                child: Text('By name',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 13)),
                              ),
                              const PopupMenuItem(
                                value: 'Price',
                                child: Text('Price',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 13)),
                              ),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: AppColors.cardBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.sort,
                                      color: AppColors.secondaryText,
                                      size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    _sortBy,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Upcoming header count
                    if (savedEvents.isNotEmpty) ...[
                      Text(
                        'Upcoming\n${savedEvents.length} saved event${savedEvents.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Content: List or Empty State
                    if (savedEvents.isEmpty) ...[
                      const SizedBox(height: 60),
                      Center(
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 340),
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryPurple
                                      .withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.bookmark_border_rounded,
                                  color: AppColors.primaryPurple,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'No saved events yet',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tap the bookmark on an event you like to find it here later.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryPurple
                                          .withValues(alpha: 0.35),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.pushReplacementNamed(
                                        context, AppRoutes.eventsDiscover);
                                  },
                                  child: const Text(
                                    'Explore events',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      ListView.builder(
                        itemCount: savedEvents.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final event = savedEvents[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EventDetailScreen(event: event),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: AppColors.cardBorder),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        event.eventImage,
                                        width: 68,
                                        height: 68,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          width: 68,
                                          height: 68,
                                          color: AppColors.searchBackground,
                                          child: const Icon(Icons.music_note,
                                              color: Colors.white54),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            event.detailCategoryBadge,
                                            style: const TextStyle(
                                              color: AppColors.accentCyan,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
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
                                          Row(
                                            children: [
                                              const Icon(Icons.calendar_today,
                                                  size: 12,
                                                  color:
                                                      AppColors.secondaryText),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${event.eventDate} • ${event.eventTime}',
                                                style: const TextStyle(
                                                    color: AppColors
                                                        .secondaryText,
                                                    fontSize: 11),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              const Icon(
                                                  Icons.location_on_outlined,
                                                  size: 12,
                                                  color:
                                                      AppColors.secondaryText),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  event.venue,
                                                  style: const TextStyle(
                                                      color: AppColors
                                                          .secondaryText,
                                                      fontSize: 11),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.bookmark,
                                          color: AppColors.primaryPurple,
                                          size: 20),
                                      onPressed: () {
                                        eventProvider
                                            .toggleBookmark(event.eventId);
                                        ScaffoldMessenger.of(context)
                                          ..hideCurrentSnackBar()
                                          ..showSnackBar(
                                            SnackBar(
                                              content: const Text(
                                                  'Removed from saved events'),
                                              backgroundColor:
                                                  AppColors.cardBackground,
                                              duration:
                                                  const Duration(seconds: 3),
                                              action: SnackBarAction(
                                                label: 'Undo',
                                                textColor:
                                                    AppColors.primaryPink,
                                                onPressed: () {
                                                  eventProvider.toggleBookmark(
                                                      event.eventId);
                                                },
                                              ),
                                            ),
                                          );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ProfileBottomNavigation(
        selectedIndex: _currentNavIndex,
        onTabSelected: (index) {
          if (index == 2) return; // Already on Events
          handleEventsBottomNav(context, index);
        },
      ),
    );
  }
}
