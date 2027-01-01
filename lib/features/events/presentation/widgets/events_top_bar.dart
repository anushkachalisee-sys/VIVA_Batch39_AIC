import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/community/presentation/pages/user_community_page.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/listener_profile/presentation/pages/listener_profile_page.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';

/// Shared top bar for the Events Discover and Upcoming Events screens.
class EventsTopBar extends StatelessWidget {
  final VoidCallback? onBackPressed;

  const EventsTopBar({super.key, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          onPressed: onBackPressed ??
              () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const DiscoverScreen()),
                  );
                }
              },
        ),
        // Center VIVA pill matching Figma header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.searchBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Image.asset(
                  AppAssets.soundwaveLogo,
                  width: 20,
                  height: 20,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.graphic_eq, size: 12, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'VIVA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Consumer<EventProvider>(
              builder: (context, eventProvider, _) {
                final unreadCount = eventProvider.unreadNotificationsCount;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 18),
                        onPressed: () {
                          Navigator.pushNamed(context, AppRoutes.notifications);
                        },
                      ),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        top: 6,
                        right: 7,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPink,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.searchBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.searchBorder),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.bookmark_border_rounded, color: Colors.white, size: 18),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.savedEvents);
                },
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const ListenerProfilePage()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.avatarPlaceholder,
                  child: ClipOval(
                    child: Image.asset(
                      AppAssets.lanaDelRey,
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(Icons.person, size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Shared event search bar matching the Figma design.
class EventsSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;
  final VoidCallback? onClearTap;

  const EventsSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilterTap,
    this.onClearTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.searchBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.searchBorder),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          filled: false,
          hintText: 'Search artists, events or venues',
          hintStyle: const TextStyle(color: AppColors.searchHint, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: AppColors.accentCyan, size: 20),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.text.isNotEmpty && onClearTap != null)
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.searchHint, size: 18),
                  onPressed: onClearTap,
                ),
              IconButton(
                icon: const Icon(Icons.tune, color: AppColors.primaryPink, size: 20),
                onPressed: onFilterTap,
              ),
            ],
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}

/// Renders an event cover image from a network URL or local asset with a
/// consistent gradient/icon fallback.
Widget buildEventCoverImage(
  String imagePath, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  double fallbackIconSize = 36,
}) {
  final trimmed = imagePath.trim();
  final isNetwork = trimmed.toLowerCase().startsWith('http://') ||
      trimmed.toLowerCase().startsWith('https://');

  Widget fallbackBuilder(BuildContext _, Object _, StackTrace? _) => Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2D1952), Color(0xFF141126)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.music_note,
            color: Colors.white54,
            size: fallbackIconSize,
          ),
        ),
      );

  if (trimmed.isEmpty) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2D1952), Color(0xFF141126)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note,
          color: Colors.white54,
          size: fallbackIconSize,
        ),
      ),
    );
  }

  if (isNetwork) {
    return Image.network(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: fallbackBuilder,
    );
  }

  return Image.asset(
    trimmed,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: fallbackBuilder,
  );
}

/// Shared bottom-navigation handler for Events screens.
void handleEventsBottomNav(BuildContext context, int index) {
  if (index == 0) {
    Navigator.pushReplacementNamed(context, AppRoutes.moodSelection);
  } else if (index == 1) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DiscoverScreen()),
    );
  } else if (index == 3) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const UserCommunityPage()),
    );
  } else if (index == 4) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ListenerProfilePage()),
    );
  }
}
