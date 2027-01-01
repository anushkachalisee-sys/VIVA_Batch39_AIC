import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/events/presentation/widgets/events_top_bar.dart';
import 'package:viva/features/events/presentation/widgets/upcoming_event_card_widget.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';
import 'event_detail_screen.dart';

class UpcomingEventsScreen extends StatefulWidget {
  const UpcomingEventsScreen({super.key});

  @override
  State<UpcomingEventsScreen> createState() => _UpcomingEventsScreenState();
}

class _UpcomingEventsScreenState extends State<UpcomingEventsScreen> {
  final int _currentNavIndex = 2; // Events index
  late final TextEditingController _searchController;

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

  @override
  Widget build(BuildContext context) {
    final eventProvider = Provider.of<EventProvider>(context);
    final isLoading = eventProvider.isLoading && eventProvider.events.isEmpty;
    final errorMessage = eventProvider.errorMessage;
    final hasError = !isLoading &&
        errorMessage != null &&
        eventProvider.events.isEmpty;
    final groupedEvents = eventProvider.groupedEventsByMonth;
    final totalCount = eventProvider.filteredEvents.length;
    final locationHeader = eventProvider.selectedLocationFilter == 'All'
        ? 'ALL CITIES'
        : eventProvider.selectedLocationFilter.toUpperCase();
    final locationFooterTitle = eventProvider.selectedLocationFilter == 'All'
        ? 'Showing events in all cities'
        : 'Showing events in ${eventProvider.selectedLocationFilter}';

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
              Text(
                'EVENTS / $locationHeader',
                style: const TextStyle(
                  color: AppColors.accentCyan,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Upcoming events',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Browse concerts and festivals by date.',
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
                onFilterTap: () {
                  _searchController.clear();
                  eventProvider.resetUpcomingFilters();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Filters reset to default'),
                      backgroundColor: AppColors.cardBackground,
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 3 Dropdown Filter Controls: Location, Date, Event Type
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildDropdownFilter(
                      label: eventProvider.selectedLocationFilter == 'All'
                          ? 'All cities'
                          : eventProvider.selectedLocationFilter,
                      isHighlighted: eventProvider.selectedLocationFilter != 'All',
                      items: const ['Kathmandu', 'Lalitpur', 'Bhaktapur', 'All'],
                      onSelected: eventProvider.setLocationFilter,
                    ),
                    const SizedBox(width: 8),
                    _buildDropdownFilter(
                      label: eventProvider.selectedDateFilter,
                      isHighlighted: eventProvider.selectedDateFilter != 'Any date',
                      items: const ['Any date', 'Today', 'This week', 'This month'],
                      onSelected: eventProvider.setDateFilter,
                    ),
                    const SizedBox(width: 8),
                    _buildDropdownFilter(
                      label: eventProvider.selectedTypeFilter,
                      isHighlighted: eventProvider.selectedTypeFilter != 'All types',
                      items: const ['All types', 'Concerts', 'Festivals', 'Live music'],
                      onSelected: eventProvider.setTypeFilter,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Event Count and Sorting Dropdown
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '$totalCount upcoming event${totalCount == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    initialValue: eventProvider.sortBy,
                    color: AppColors.cardBackground,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onSelected: eventProvider.setSortBy,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'Soonest first',
                        child: Text('Soonest first', style: TextStyle(color: Colors.white)),
                      ),
                      PopupMenuItem(
                        value: 'Latest first',
                        child: Text('Latest first', style: TextStyle(color: Colors.white)),
                      ),
                      PopupMenuItem(
                        value: 'Price: Low to High',
                        child: Text('Price: Low to High', style: TextStyle(color: Colors.white)),
                      ),
                      PopupMenuItem(
                        value: 'Price: High to Low',
                        child: Text('Price: High to Low', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                    child: Row(
                      children: [
                        Text(
                          eventProvider.sortBy,
                          style: const TextStyle(
                            color: AppColors.accentCyan,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down, color: AppColors.accentCyan, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Grouped Event List by Month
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
                        'Loading upcoming events...',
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
              else if (groupedEvents.isEmpty)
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
                      const Icon(Icons.search_off, color: AppColors.secondaryText, size: 36),
                      const SizedBox(height: 12),
                      const Text(
                        'No upcoming events match your filter criteria.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          eventProvider.resetUpcomingFilters();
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
              else
                ...groupedEvents.entries.map((entry) {
                  final month = entry.key;
                  final eventsInMonth = entry.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        month,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...eventsInMonth.map(
                        (evt) => UpcomingEventCardWidget(
                          event: evt,
                          compactDiscoverStyle: false,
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
                      const SizedBox(height: 12),
                    ],
                  );
                }),
              const SizedBox(height: 6),

              // Location Information Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: AppColors.accentCyan, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            locationFooterTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Change the location filter to explore another city.',
                            style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ProfileBottomNavigation(
        selectedIndex: _currentNavIndex,
        onTabSelected: (index) {
          if (index == 2) {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          } else {
            handleEventsBottomNav(context, index);
          }
        },
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required bool isHighlighted,
    required List<String> items,
    required Function(String) onSelected,
  }) {
    return PopupMenuButton<String>(
      color: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: onSelected,
      itemBuilder: (_) => items
          .map(
            (item) => PopupMenuItem(
              value: item,
              child: Text(item, style: const TextStyle(color: Colors.white)),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isHighlighted
              ? AppColors.primaryPurple.withValues(alpha: 0.25)
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHighlighted ? AppColors.primaryPurple : AppColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isHighlighted ? Colors.white : AppColors.secondaryText,
                fontSize: 12,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              color: isHighlighted ? Colors.white : AppColors.secondaryText,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
