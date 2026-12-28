import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/events/data/models/concert_buddy_model.dart';
import 'package:viva/features/events/presentation/widgets/attendee_profile_header.dart';
import 'package:viva/features/events/presentation/widgets/buddy_request_button.dart';
import 'package:viva/features/events/presentation/widgets/safety_notice.dart';
import 'package:viva/features/events/presentation/widgets/shared_artist_chip.dart';
import 'package:viva/features/events/presentation/widgets/shared_concert_card.dart';

class AttendeeProfileScreen extends StatefulWidget {
  final AttendeeModel attendee;

  const AttendeeProfileScreen({
    super.key,
    required this.attendee,
  });

  @override
  State<AttendeeProfileScreen> createState() => _AttendeeProfileScreenState();
}

class _AttendeeProfileScreenState extends State<AttendeeProfileScreen> {
  late bool _isRequestSent;

  @override
  void initState() {
    super.initState();
    _isRequestSent = widget.attendee.isRequestSent;
  }

  void _handleBuddyRequest() {
    if (_isRequestSent) return;

    setState(() {
      _isRequestSent = true;
      widget.attendee.isRequestSent = true;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: AppColors.success, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Buddy request sent successfully!',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.cardBackground,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.cardBorder),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.share, color: Colors.white),
                title: const Text('Share Profile', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile link copied to clipboard.')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.report_gmailerrorred, color: AppColors.primaryPink),
                title: const Text('Report Profile', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile reported. Thank you for keeping VIVA safe.')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.block, color: AppColors.error),
                title: const Text('Block User', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User blocked.')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendee = widget.attendee;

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
        title: const Text(
          'Attendee profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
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
                  icon: const Icon(Icons.more_horiz, color: Colors.white, size: 18),
                  onPressed: () => _showMoreOptions(context),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AttendeeProfileHeader(attendee: attendee),
                const SizedBox(height: 24),
                Text(
                  'About ${attendee.name.split(' ').first}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  attendee.about,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Shared music taste',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${attendee.sharedMusicTaste.length} shared artist${attendee.sharedMusicTaste.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: attendee.sharedMusicTaste.map((artist) {
                    return SharedArtistChip(artistName: artist);
                  }).toList(),
                ),
                const SizedBox(height: 24),
                const Text(
                  "You're both going",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SharedConcertCard(concert: attendee.concert),
                const SizedBox(height: 20),
                const SafetyNotice(message: 'For a first meetup, choose a public place.'),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.95),
                border: const Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BuddyRequestButton(
                      isRequestSent: _isRequestSent,
                      onPressed: _handleBuddyRequest,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRequestSent
                          ? 'Request sent! You can chat once ${attendee.name.split(' ').first} accepts.'
                          : 'You can chat once ${attendee.name.split(' ').first} accepts.',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
