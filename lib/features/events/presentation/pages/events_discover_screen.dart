import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/events/presentation/widgets/events_top_bar.dart';
import 'package:viva/features/events/presentation/widgets/featured_event_card.dart';
import 'package:viva/features/events/presentation/widgets/find_buddy_card.dart';
import 'package:viva/features/events/presentation/widgets/upcoming_event_card_widget.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';
import 'event_detail_screen.dart';
import 'upcoming_events_screen.dart';

class EventsDiscoverScreen extends StatefulWidget {
  const EventsDiscoverScreen({super.key});

  @override
  State<EventsDiscoverScreen> createState() => _EventsDiscoverScreenState();
}

class _EventsDiscoverScreenState extends State<EventsDiscoverScreen> {
  final int _currentNavIndex = 2; // Events index
  late final TextEditingController _searchController;

  static const List<String> _categories = [
    'Nearby',
    'This week',
    'Concerts',
    'Festivals',
  ];

  @override
  void initState() {
    super.initState();
    final eventProvider = context.read<EventProvider>();
    _searchController = TextEditingController(text: eventProvider.searchQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<EventProvider>().loadEvents();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openUpcomingEvents() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UpcomingEventsScreen()),
    ).then((_) {
      if (!mounted) return;
      final providerQuery = context.read<EventProvider>().searchQuery;
      if (_searchController.text != providerQuery) {
        _searchController.text = providerQuery;
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = Provider.of<EventProvider>(context);
    final isLoading = eventProvider.isLoading && eventProvider.events.isEmpty;
    final errorMessage = eventProvider.errorMessage;
    final hasError = !isLoading &&
        errorMessage != null &&
        eventProvider.events.isEmpty;

    final featured = eventProvider.discoverFeaturedEvent;
    final upcomingList = eventProvider.discoverUpcomingEvents;
    final recommendedList = eventProvider.recommendedEvents;
    final followedList = eventProvider.followedArtistEvents;
    final hasNoResults = featured == null &&
        upcomingList.isEmpty &&
        recommendedList.isEmpty &&
        followedList.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EventsTopBar(),
              const SizedBox(height: 18),

              // Header
              const Text(
                'LIVE MUSIC / KATHMANDU',
                style: TextStyle(
                  color: AppColors.accentCyan,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Discover events',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Find your next night of live music.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),

              // Search Bar
              EventsSearchBar(
                controller: _searchController,
                onChanged: (val) {
                  eventProvider.setSearchQuery(val);
                  setState(() {});
                },
                onClearTap: () {
                  _searchController.clear();
                  eventProvider.setSearchQuery('');
                  setState(() {});
                },
                onFilterTap: _openUpcomingEvents,
              ),
              const SizedBox(height: 16),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _categories
                      .map((cat) => _buildFilterChip(eventProvider, cat))
                      .toList(),
                ),
              ),
              const SizedBox(height: 20),

              if (isLoading)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: const Column(
                    children: [
                      CircularProgressIndicator(color: AppColors.accentCyan),
                      SizedBox(height: 14),
                      Text(
                        'Loading events...',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )
              else if (hasError)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.primaryPink,
                        size: 36,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () =>
                            eventProvider.loadEvents(forceRefresh: true),
                        child: const Text(
                          'Retry',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                )
              else if (hasNoResults)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.event_busy, color: AppColors.secondaryText, size: 36),
                      const SizedBox(height: 12),
                      const Text(
                        'No events match your search or category.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          eventProvider.resetDiscoverFilters();
                        },
                        child: const Text(
                          'Reset filters',
                          style: TextStyle(
                            color: AppColors.accentCyan,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                // Featured Event Card
                if (featured != null) ...[
                  FeaturedEventCard(
                    event: featured,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(event: featured),
                        ),
                      );
                    },
                    onBookmarkTap: () => eventProvider.toggleBookmark(featured.eventId),
                  ),
                  const SizedBox(height: 24),
                ],

                // For You Section (personalized by followed artists & preferred genres)
                if (recommendedList.isNotEmpty) ...[
                  const Text(
                    'For You',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...recommendedList.map(
                    (evt) => UpcomingEventCardWidget(
                      event: evt,
                      compactDiscoverStyle: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventDetailScreen(event: evt),
                          ),
                        );
                      },
                      onBookmarkTap: () =>
                          eventProvider.toggleBookmark(evt.eventId),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Following Artists Section (US11)
                if (followedList.isNotEmpty) ...[
                  const Text(
                    'Following Artists',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...followedList.map(
                    (evt) => UpcomingEventCardWidget(
                      event: evt,
                      compactDiscoverStyle: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventDetailScreen(event: evt),
                          ),
                        );
                      },
                      onBookmarkTap: () =>
                          eventProvider.toggleBookmark(evt.eventId),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Upcoming Events Section
                if (upcomingList.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Upcoming events',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _openUpcomingEvents,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'See all',
                              style: TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(Icons.chevron_right, color: AppColors.accentCyan, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...upcomingList.map(
                    (evt) => UpcomingEventCardWidget(
                      event: evt,
                      compactDiscoverStyle: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventDetailScreen(event: evt),
                          ),
                        );
                      },
                      onBookmarkTap: () => eventProvider.toggleBookmark(evt.eventId),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],

              const SizedBox(height: 8),

              // Find a Buddy Section
              const FindBuddyCard(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ProfileBottomNavigation(
        selectedIndex: _currentNavIndex,
        onTabSelected: (index) {
          if (index != 2) {
            handleEventsBottomNav(context, index);
          }
        },
      ),
    );
  }

  Widget _buildFilterChip(EventProvider provider, String category) {
    final isSelected = provider.selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTap: () => provider.setSelectedCategory(category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryPurple.withValues(alpha: 0.25)
                : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
            ),
          ),
          child: Text(
            category,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.secondaryText,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
