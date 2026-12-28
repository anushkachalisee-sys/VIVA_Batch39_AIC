import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/community/presentation/pages/user_community_page.dart';
import 'package:viva/features/events/data/models/concert_buddy_model.dart';
import 'package:viva/features/events/presentation/pages/attendee_profile_screen.dart';
import 'package:viva/features/events/presentation/widgets/attendee_card.dart';
import 'package:viva/features/events/presentation/widgets/attendee_filter_chip.dart';
import 'package:viva/features/events/presentation/widgets/concert_info_card.dart';
import 'package:viva/features/listener_profile/presentation/pages/listener_profile_page.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/mood/presentation/pages/mood_selection_page.dart';

class ConcertBuddiesScreen extends StatefulWidget {
  const ConcertBuddiesScreen({super.key});

  @override
  State<ConcertBuddiesScreen> createState() => _ConcertBuddiesScreenState();
}

class _ConcertBuddiesScreenState extends State<ConcertBuddiesScreen> {
  late ConcertInfoModel _currentConcert;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Shared taste', 'Going solo', 'Pre-show'];

  @override
  void initState() {
    super.initState();
    _currentConcert = MockConcertBuddyData.defaultConcert;
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showChangeConcertSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppColors.cardBorder),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Concert',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...MockConcertBuddyData.availableConcerts.map((concert) {
                final isSelected = concert.id == _currentConcert.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryPurple.withValues(alpha: 0.2) : AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
                    ),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        concert.imageAsset,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.music_note, color: AppColors.accentCyan),
                      ),
                    ),
                    title: Text(
                      concert.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${concert.date} · ${concert.venue}',
                      style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: AppColors.accentCyan)
                        : null,
                    onTap: () {
                      setState(() {
                        _currentConcert = concert;
                      });
                      Navigator.pop(context);
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _onBottomNavSelected(BuildContext context, int index) {
    if (index == 0) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MoodSelectionScreen()));
    } else if (index == 1) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DiscoverScreen()));
    } else if (index == 2) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const UserCommunityPage()));
    } else if (index == 3) {
      // Already on Community / Concert Buddies
    } else if (index == 4) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ListenerProfilePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final allAttendees = MockConcertBuddyData.getAttendeesForConcert(_currentConcert.id);
    
    final filteredAttendees = allAttendees.where((attendee) {
      final matchesSearch = _searchQuery.isEmpty ||
          attendee.name.toLowerCase().contains(_searchQuery) ||
          attendee.sharedArtists.any((artist) => artist.toLowerCase().contains(_searchQuery));

      if (!matchesSearch) return false;

      if (_selectedFilter == 'Shared taste') {
        return attendee.sharedArtists.isNotEmpty;
      } else if (_selectedFilter == 'Going solo') {
        return attendee.attendancePreference.toLowerCase().contains('solo');
      } else if (_selectedFilter == 'Pre-show') {
        return attendee.attendancePreference.toLowerCase().contains('pre-show') ||
            attendee.attendancePreference.toLowerCase().contains('meetup');
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.searchBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Concert buddies',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Meet people going to your show.',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConcertInfoCard(
                    concert: _currentConcert,
                    onChangeConcert: _showChangeConcertSheet,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.searchBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Search by name or artist',
                        hintStyle: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: AppColors.accentCyan, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      itemBuilder: (context, index) {
                        final filter = _filters[index];
                        return AttendeeFilterChip(
                          label: filter,
                          isSelected: _selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Going to this show',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${filteredAttendees.length} attendee${filteredAttendees.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (filteredAttendees.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      alignment: Alignment.center,
                      child: Column(
                        children: const [
                          Icon(Icons.people_outline, color: AppColors.secondaryText, size: 40),
                          SizedBox(height: 12),
                          Text(
                            'No attendees found matching your search.',
                            style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredAttendees.map((attendee) {
                      return AttendeeCard(
                        attendee: attendee,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AttendeeProfileScreen(attendee: attendee),
                            ),
                          );
                        },
                      );
                    }),
                ],
              ),
            ),
          ),
          ProfileBottomNavigation(
            selectedIndex: 3,
            onTabSelected: (index) => _onBottomNavSelected(context, index),
          ),
        ],
      ),
    );
  }
}
