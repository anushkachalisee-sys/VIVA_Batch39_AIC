import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';

/// Screen displaying detailed event venue location, interactive map preview,
/// location directions, address copying, and Google Maps launching.
class EventLocationScreen extends StatefulWidget {
  final EventModel? event;

  const EventLocationScreen({super.key, this.event});

  @override
  State<EventLocationScreen> createState() => _EventLocationScreenState();
}

class _EventLocationScreenState extends State<EventLocationScreen> {
  double _zoomLevel = 1.0;
  Offset _mapOffset = Offset.zero;

  void _zoomIn() {
    setState(() {
      _zoomLevel = (_zoomLevel + 0.25).clamp(0.75, 2.25);
    });
  }

  void _zoomOut() {
    setState(() {
      _zoomLevel = (_zoomLevel - 0.25).clamp(0.75, 2.25);
    });
  }

  void _resetMap() {
    setState(() {
      _zoomLevel = 1.0;
      _mapOffset = Offset.zero;
    });
  }

  void _copyAddressToClipboard(BuildContext context, String fullAddress) {
    if (fullAddress.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No address available to copy.'),
          backgroundColor: AppColors.cardBackground,
        ),
      );
      return;
    }

    Clipboard.setData(ClipboardData(text: fullAddress));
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
                  'Venue address copied to clipboard!',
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

  Future<void> _openInGoogleMaps(BuildContext context, EventModel event) async {
    final searchTerms = '${event.venue}, ${event.address}'.trim();
    if (searchTerms.replaceAll(',', '').trim().isEmpty) {
      _showErrorSnackBar(context, 'Invalid or missing venue location information.');
      return;
    }

    final encodedQuery = Uri.encodeComponent(searchTerms);
    final googleMapsWebUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedQuery');
    final googleMapsAppUrl = Uri.parse('geo:0,0?q=$encodedQuery');

    try {
      bool launched = false;
      if (await canLaunchUrl(googleMapsWebUrl)) {
        launched = await launchUrl(
          googleMapsWebUrl,
          mode: LaunchMode.externalApplication,
        );
      } else if (await canLaunchUrl(googleMapsAppUrl)) {
        launched = await launchUrl(
          googleMapsAppUrl,
          mode: LaunchMode.externalApplication,
        );
      }

      if (!launched) {
        if (!context.mounted) return;
        _showErrorSnackBar(
          context,
          'Could not open Google Maps. Please check your browser or maps application.',
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      _showErrorSnackBar(context, 'Failed to launch Google Maps: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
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
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = Provider.of<EventProvider>(context);
    final currentEvent = widget.event ??
        eventProvider.featuredEvent ??
        (eventProvider.events.isNotEmpty ? eventProvider.events.first : null) ??
        EventModel(
          eventId: 'fallback_loc',
          eventName: 'Luna Rae — Live in Kathmandu',
          artistName: 'Luna Rae',
          eventImage: AppAssets.lanaDelRey,
          eventDate: '18 Oct',
          eventTime: '7:00 PM',
          venue: 'Hyatt Regency, Kathmandu',
          address: 'Taragaon, Boudha, Kathmandu 44600, Nepal',
          location: 'Kathmandu',
          category: 'Concerts',
          description: 'Live concert at Hyatt Regency arena.',
          ticketPrice: 2500.0,
          isFeatured: true,
          isBookmarked: false,
          monthGroup: 'October',
          isThisWeek: true,
        );

    final fullAddressText = '${currentEvent.venue}, ${currentEvent.address}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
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
          'Venue & Location',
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
                  icon: const Icon(Icons.copy_outlined, color: AppColors.accentCyan, size: 18),
                  tooltip: 'Copy Venue Address',
                  onPressed: () => _copyAddressToClipboard(context, fullAddressText),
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
            padding: const EdgeInsets.fromLTRB(20.0, 14.0, 20.0, 120.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Event Brief Banner Header
                _buildEventHeaderCard(currentEvent),
                const SizedBox(height: 20),

                // 2. Section Header: Venue Map Preview
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Venue Map Preview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_searching, color: AppColors.accentCyan, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            currentEvent.location,
                            style: const TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 3. Map Preview Card Widget
                _buildMapPreviewCard(currentEvent),
                const SizedBox(height: 20),

                // 4. Prominent Open in Google Maps Button
                _buildOpenInMapsButton(context, currentEvent),
                const SizedBox(height: 24),

                // 5. Venue Address & Details Section
                _buildAddressDetailsSection(context, currentEvent, fullAddressText),
                const SizedBox(height: 20),

                // 6. Directions & Venue Access Information
                _buildDirectionsInfoSection(currentEvent),
              ],
            ),
          ),

          // Floating Action Bottom Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.cardBackground,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentEvent.venue,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currentEvent.location,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryPurple.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          minimumSize: const Size(160, 48),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _openInGoogleMaps(context, currentEvent),
                        icon: const Icon(Icons.map_sharp, color: Colors.white, size: 18),
                        label: const Text(
                          'Open Maps',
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
          ),
        ],
      ),
    );
  }

  Widget _buildEventHeaderCard(EventModel event) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomLeft: Radius.circular(20),
            ),
            child: Image.asset(
              event.eventImage,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 100,
                height: 100,
                color: AppColors.searchBackground,
                child: const Icon(Icons.music_note, color: AppColors.primaryPurple, size: 36),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.detailCategoryBadge,
                    style: const TextStyle(
                      color: AppColors.accentCyan,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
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
                  const SizedBox(height: 2),
                  Text(
                    'by ${event.artistName}',
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_outlined, color: AppColors.primaryPink, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${event.eventDate} • ${event.eventTime}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPreviewCard(EventModel event) {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF131124),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            // Interactive Scalable Custom Vector Map Painter
            GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  _mapOffset += details.delta;
                });
              },
              child: Transform.scale(
                scale: _zoomLevel,
                child: Transform.translate(
                  offset: _mapOffset,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _VenueMapPainter(
                      venueName: event.venue,
                      cityName: event.location,
                    ),
                  ),
                ),
              ),
            ),

            // Compass & Re-center Overlay Button
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Icon(Icons.explore, color: AppColors.accentCyan, size: 20),
              ),
            ),

            // Map Zoom Controls (+ / - / Reset)
            Positioned(
              top: 14,
              right: 14,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildMapControlButton(
                    icon: Icons.add,
                    tooltip: 'Zoom In',
                    onPressed: _zoomIn,
                  ),
                  const SizedBox(height: 8),
                  _buildMapControlButton(
                    icon: Icons.remove,
                    tooltip: 'Zoom Out',
                    onPressed: _zoomOut,
                  ),
                  const SizedBox(height: 8),
                  _buildMapControlButton(
                    icon: Icons.my_location,
                    tooltip: 'Center Location',
                    onPressed: _resetMap,
                  ),
                ],
              ),
            ),

            // Venue Overlay Info Banner at Bottom of Map
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPink.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.pin_drop, color: AppColors.primaryPink, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            event.venue,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            event.address,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapControlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.85),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: Colors.white, size: 18),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildOpenInMapsButton(BuildContext context, EventModel event) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => _openInGoogleMaps(context, event),
          icon: const Icon(Icons.map, color: Colors.white, size: 22),
          label: const Text(
            'Open in Google Maps',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressDetailsSection(
      BuildContext context, EventModel event, String fullAddress) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.place, color: AppColors.accentCyan, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Location Information',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => _copyAddressToClipboard(context, fullAddress),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.content_copy, color: AppColors.accentCyan, size: 13),
                      SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(
                          color: AppColors.accentCyan,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildInfoRow(
            icon: Icons.storefront,
            label: 'Venue Name',
            value: event.venue,
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Street Address',
            value: event.address,
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildInfoRow(
            icon: Icons.location_city,
            label: 'City & Region',
            value: '${event.location}, Nepal',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.secondaryText, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDirectionsInfoSection(EventModel event) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.directions_outlined, color: AppColors.primaryPink, size: 20),
              SizedBox(width: 8),
              Text(
                'Directions & Access',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildDirectionItem(
            icon: Icons.door_front_door_outlined,
            title: 'Entry Gate',
            details: 'Main Gate 1 • Wristband check-in opens 1 hour prior to ${event.eventTime}.',
          ),
          const SizedBox(height: 12),
          _buildDirectionItem(
            icon: Icons.local_parking_outlined,
            title: 'Parking & Transit',
            details: 'On-site vehicle parking available at Gate 2. Public bus & taxi drop-off area near venue plaza.',
          ),
          const SizedBox(height: 12),
          _buildDirectionItem(
            icon: Icons.shield_outlined,
            title: 'Security Notice',
            details: 'Valid e-ticket or QR code and government ID required at entry.',
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionItem({
    required IconData icon,
    required String title,
    required String details,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.searchBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primaryPurple, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  details,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter that draws a dark-themed stylized map with roads, rivers, grid lines,
/// arterial highways, land zones, and a pulsing venue location pin marker.
class _VenueMapPainter extends CustomPainter {
  final String venueName;
  final String cityName;

  _VenueMapPainter({
    required this.venueName,
    required this.cityName,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background terrain fill
    final bgPaint = Paint()..color = const Color(0xFF110E20);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Green land/park zones
    final parkPaint = Paint()
      ..color = const Color(0xFF1A2624)
      ..style = PaintingStyle.fill;
    final pathPark1 = Path()
      ..addOval(Rect.fromCircle(center: Offset(size.width * 0.2, size.height * 0.3), radius: 60));
    final pathPark2 = Path()
      ..addOval(Rect.fromCircle(center: Offset(size.width * 0.85, size.height * 0.75), radius: 80));
    canvas.drawPath(pathPark1, parkPaint);
    canvas.drawPath(pathPark2, parkPaint);

    // River / Water body
    final riverPaint = Paint()
      ..color = const Color(0xFF0F2634)
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(0, size.height * 0.15)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.45,
        size.width,
        size.height * 0.35,
      );
    canvas.drawPath(riverPath, riverPaint);

    // Grid lines for map layout
    final gridPaint = Paint()
      ..color = const Color(0xFF1F1A38).withValues(alpha: 0.6)
      ..strokeWidth = 1.0;

    const gridStep = 40.0;
    for (double x = 0; x < size.width; x += gridStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Secondary streets
    final streetPaint = Paint()
      ..color = const Color(0xFF282147)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final streetPath = Path();
    streetPath.moveTo(size.width * 0.1, 0);
    streetPath.lineTo(size.width * 0.5, size.height);
    streetPath.moveTo(0, size.height * 0.7);
    streetPath.lineTo(size.width, size.height * 0.6);
    streetPath.moveTo(size.width * 0.3, size.height * 0.2);
    streetPath.lineTo(size.width * 0.9, size.height * 0.9);
    canvas.drawPath(streetPath, streetPaint);

    // Major Arterial Highways
    final highwayPaint = Paint()
      ..color = const Color(0xFF3F3369)
      ..strokeWidth = 7.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final hwyPath1 = Path()
      ..moveTo(0, size.height * 0.5)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.4,
        size.width * 0.7,
        size.height * 0.6,
        size.width,
        size.height * 0.45,
      );
    canvas.drawPath(hwyPath1, highwayPaint);

    final hwyPath2 = Path()
      ..moveTo(size.width * 0.5, 0)
      ..lineTo(size.width * 0.5, size.height);
    canvas.drawPath(hwyPath2, highwayPaint);

    // Venue Center Marker Pin (Center of map: width * 0.5, height * 0.45)
    final venueCenter = Offset(size.width * 0.5, size.height * 0.42);

    // Outer Pulsing Glow Rings
    final glowPaint3 = Paint()
      ..color = AppColors.primaryPink.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    final glowPaint2 = Paint()
      ..color = AppColors.primaryPink.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final glowPaint1 = Paint()
      ..color = AppColors.primaryPurple.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(venueCenter, 44, glowPaint3);
    canvas.drawCircle(venueCenter, 30, glowPaint2);
    canvas.drawCircle(venueCenter, 18, glowPaint1);

    // Main Location Pin Base Circle
    final pinCirclePaint = Paint()
      ..color = AppColors.primaryPink
      ..style = PaintingStyle.fill;
    canvas.drawCircle(venueCenter, 12, pinCirclePaint);

    // Inner White Dot
    final innerDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(venueCenter, 5, innerDotPaint);

    // Pin Label Badge
    final labelBgPaint = Paint()
      ..color = const Color(0xFF1D1735)
      ..style = PaintingStyle.fill;
    final labelBorderPaint = Paint()
      ..color = AppColors.primaryPink
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const labelText = 'VENUE LOCATION';
    final textPainter = TextPainter(
      text: const TextSpan(
        text: labelText,
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final labelWidth = textPainter.width + 16;
    const labelHeight = 22.0;
    final labelRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(venueCenter.dx, venueCenter.dy - 32),
        width: labelWidth,
        height: labelHeight,
      ),
      const Radius.circular(11),
    );

    canvas.drawRRect(labelRect, labelBgPaint);
    canvas.drawRRect(labelRect, labelBorderPaint);
    textPainter.paint(
      canvas,
      Offset(venueCenter.dx - (textPainter.width / 2), venueCenter.dy - 32 - (textPainter.height / 2)),
    );
  }

  @override
  bool shouldRepaint(covariant _VenueMapPainter oldDelegate) {
    return oldDelegate.venueName != venueName || oldDelegate.cityName != cityName;
  }
}
