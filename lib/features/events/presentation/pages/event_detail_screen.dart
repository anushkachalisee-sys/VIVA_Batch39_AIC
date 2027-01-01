import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/di/dependency_injection.dart';
import 'package:viva/core/services/external_url_service.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/events/presentation/viewmodels/event_details_viewmodel.dart';
import 'package:viva/features/events/presentation/widgets/events_top_bar.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel? event;
  final String? eventId;
  final EventDetailsViewModel? viewModel;

  const EventDetailScreen({
    super.key,
    this.event,
    this.eventId,
    this.viewModel,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  EventDetailsViewModel? _viewModel;
  bool _ownsViewModel = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final providedVm = widget.viewModel;
    if (providedVm != null) {
      _viewModel = providedVm;
      _ownsViewModel = false;
    } else {
      final treeVm = _tryRead<EventDetailsViewModel>(context);
      if (treeVm != null) {
        _viewModel = treeVm;
        _ownsViewModel = false;
      } else {
        final eventProvider = _tryRead<EventProvider>(context);
        final treeRepo = _tryRead<EventRepository>(context);
        final treeUrlService = _tryRead<ExternalUrlService>(context);

        final resolvedRepo = treeRepo ??
            (widget.event != null
                ? _SuppliedEventFallbackRepository(widget.event!)
                : DependencyInjection.eventRepository);

        _viewModel = DependencyInjection.createEventDetailsViewModel(
          repository: resolvedRepo,
          urlService: treeUrlService ?? DependencyInjection.externalUrlService,
          eventProvider: eventProvider,
        );
        _ownsViewModel = true;
      }
    }

    _viewModel!.loadEvent(
      initialEvent: widget.event,
      eventId: widget.eventId,
    );
  }

  @override
  void didUpdateWidget(covariant EventDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.event != oldWidget.event ||
        widget.eventId != oldWidget.eventId) {
      _viewModel?.loadEvent(
        initialEvent: widget.event,
        eventId: widget.eventId,
      );
    }
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel?.dispose();
    }
    super.dispose();
  }

  static T? _tryRead<T>(BuildContext context) {
    try {
      return Provider.of<T>(context, listen: false);
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.cardBackground,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _handleOpenTicketUrl(
    BuildContext context,
    EventDetailsViewModel vm,
    EventModel currentEvent,
  ) async {
    if (currentEvent.isCancelled) {
      _showSnackBar(context, 'This event has been cancelled.');
      return;
    }
    if (_isSoldOut(currentEvent)) {
      _showSnackBar(context, 'Tickets for this event are sold out.');
      return;
    }

    final result = await vm.openTicketUrl();
    if (!context.mounted) return;
    if (!result.isSuccess) {
      _showSnackBar(
        context,
        result.errorMessage ?? 'Official ticket link is not available.',
      );
    }
  }

  void _showTicketLinkInfo(
    BuildContext context,
    EventDetailsViewModel vm,
    EventModel currentEvent,
  ) {
    if (currentEvent.isCancelled) {
      _showSnackBar(context, 'This event has been cancelled.');
      return;
    }

    if (!vm.hasValidTicketUrl) {
      _showSnackBar(
        context,
        vm.ticketUrlValidation.errorMessage ??
            'Official ticket link is not available for this event.',
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          title: const Row(
            children: [
              Icon(Icons.confirmation_number, color: AppColors.accentCyan, size: 24),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Official Ticket Link',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Access official bookings for ${currentEvent.eventName}:',
                style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.searchBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  currentEvent.ticketUrl,
                  style: const TextStyle(color: AppColors.accentCyan, fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Opens in your external browser.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _handleOpenTicketUrl(context, vm, currentEvent);
              },
              child: const Text('Open Link'),
            ),
          ],
        );
      },
    );
  }

  void _navigateToLocationScreen(BuildContext context, EventModel currentEvent) {
    Navigator.pushNamed(
      context,
      AppRoutes.eventLocation,
      arguments: currentEvent,
    );
  }

  void _showMapInfo(BuildContext context, EventModel currentEvent) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          title: const Row(
            children: [
              Icon(Icons.map, color: AppColors.primaryPink, size: 24),
              SizedBox(width: 10),
              Text(
                'Venue Location',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentEvent.venue,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                currentEvent.address,
                style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'City: ${currentEvent.location}',
                style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                _navigateToLocationScreen(context, currentEvent);
              },
              child: const Text('Get Directions'),
            ),
          ],
        );
      },
    );
  }

  static bool _isSoldOut(EventModel event) {
    final status = event.availabilityStatus.trim().toLowerCase();
    return status == 'sold out' || status == 'sold_out';
  }

  static bool _isFreeEvent(EventModel event) => event.ticketPrice <= 0;

  static String _formatTicketPrice(EventModel event) {
    return _isFreeEvent(event)
        ? 'Free'
        : EventModel.formatPrice(event.ticketPrice);
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context, {
    EventDetailsViewModel? vm,
    EventModel? currentEvent,
  }) {
    final isBookmarked = vm?.isBookmarked ?? false;
    return AppBar(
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
        'Event Details',
        style: TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: currentEvent == null || vm == null
          ? null
          : [
              // Share Button
              Padding(
                padding: const EdgeInsets.only(right: 8),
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
                      icon: const Icon(
                        Icons.share_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                      onPressed: () {
                        final shareText = vm.hasValidTicketUrl
                            ? '${currentEvent.eventName} — ${currentEvent.ticketUrl}'
                            : currentEvent.eventName;
                        Clipboard.setData(ClipboardData(text: shareText));
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Event link copied to clipboard!'),
                              backgroundColor: AppColors.cardBackground,
                              duration: Duration(seconds: 1),
                            ),
                          );
                      },
                    ),
                  ),
                ),
              ),
              // Bookmark Button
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
                      icon: Icon(
                        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: isBookmarked
                            ? AppColors.primaryPurple
                            : Colors.white,
                        size: 18,
                      ),
                      onPressed: () async {
                        final nextState = await vm.toggleBookmark();
                        if (!context.mounted) return;
                        final bookmarkErr = vm.bookmarkErrorMessage;
                        if (bookmarkErr != null && bookmarkErr.isNotEmpty) {
                          _showSnackBar(context, bookmarkErr);
                          return;
                        }
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                nextState
                                    ? 'Event bookmarked!'
                                    : 'Removed bookmark',
                              ),
                              backgroundColor: AppColors.cardBackground,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                      },
                    ),
                  ),
                ),
              ),
            ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = _viewModel!;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (vm.isLoading) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: _buildAppBar(context),
            body: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.accentCyan),
                  SizedBox(height: 14),
                  Text(
                    'Loading event details...',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (vm.hasError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: _buildAppBar(context),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.primaryPink,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        vm.errorMessage ?? 'Unable to load event details.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          vm.loadEvent(
                            eventId: widget.eventId ?? vm.activeEventId,
                            forceRefresh: true,
                          );
                        },
                        child: const Text(
                          'Retry',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final currentEvent = vm.event;
        if (vm.isEmpty || currentEvent == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: _buildAppBar(context),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_busy,
                        color: AppColors.secondaryText,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Event not found',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'This event may have been removed or is no longer available.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      if (Navigator.canPop(context)) ...[
                        const SizedBox(height: 16),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accentCyan,
                            side: const BorderSide(color: AppColors.cardBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Go Back'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final isCancelled = currentEvent.isCancelled;
        final isSoldOut = _isSoldOut(currentEvent);
        final isFree = _isFreeEvent(currentEvent);
        final canOpenTicket = !isCancelled && !isSoldOut;
        final statusLabel = isCancelled
            ? 'Cancelled'
            : currentEvent.availabilityStatus;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(context, vm: vm, currentEvent: currentEvent),
          body: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 110.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Event Cover Section with stacked Date Badge
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: buildEventCoverImage(
                            currentEvent.eventImage,
                            height: 260,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            fallbackIconSize: 56,
                          ),
                        ),
                        Positioned(
                          top: 14,
                          right: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  currentEvent.shortDay,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    height: 1.0,
                                  ),
                                ),
                                if (currentEvent.shortMonth.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    currentEvent.shortMonth,
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // B. Event Information: Category Eyebrow & Title & Artist
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            currentEvent.detailCategoryBadge,
                            style: const TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isCancelled
                                ? AppColors.primaryPink.withValues(alpha: 0.2)
                                : AppColors.primaryPurple.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isCancelled
                                  ? AppColors.primaryPink.withValues(alpha: 0.5)
                                  : AppColors.primaryPurple.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            statusLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentEvent.eventName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Artist: ${currentEvent.artistName}',
                      style: const TextStyle(
                        color: AppColors.primaryPurple,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // C. Date and Time Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primaryPink.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.calendar_today,
                              color: AppColors.primaryPink,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Date & Time',
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${currentEvent.eventDate} • ${currentEvent.eventTime} – ${currentEvent.endTime}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // D. Venue Details Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => _showMapInfo(context, currentEvent),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentCyan
                                        .withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.location_on_outlined,
                                    color: AppColors.accentCyan,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Venue & Location',
                                        style: TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        currentEvent.venue,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        currentEvent.address,
                                        style: const TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: AppColors.cardBorder),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.accentCyan,
                                side: const BorderSide(color: AppColors.cardBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              onPressed: () =>
                                  _navigateToLocationScreen(context, currentEvent),
                              icon: const Icon(Icons.map, size: 16),
                              label: const Text(
                                'View on Map',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // E. About the Event
                    const Text(
                      'About This Event',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentEvent.description,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // F. Ticket Information Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ticket Information',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(
                                child: Text(
                                  'Admission',
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  _formatTicketPrice(currentEvent),
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(
                                child: Text(
                                  'Availability',
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  statusLabel,
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    color: isCancelled
                                        ? AppColors.primaryPink
                                        : AppColors.accentCyan,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: AppColors.cardBorder),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(
                                child: Text(
                                  'Official Ticket Link',
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (isCancelled)
                                const Flexible(
                                  child: Text(
                                    'Unavailable (Cancelled)',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              else if (vm.hasValidTicketUrl)
                                Flexible(
                                  child: GestureDetector(
                                    onTap: () => _showTicketLinkInfo(
                                      context,
                                      vm,
                                      currentEvent,
                                    ),
                                    child: const Text(
                                      'View URL',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        color: AppColors.primaryPurple,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                const Flexible(
                                  child: Text(
                                    'Unavailable',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // G. Fixed Bottom Ticket Section & External Ticket Link Button
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.cardBackground,
                    border: Border(
                      top: BorderSide(color: AppColors.cardBorder),
                    ),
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
                                isFree ? 'Entry' : 'Tickets from',
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatTicketPrice(currentEvent),
                                style: const TextStyle(
                                  color: AppColors.accentCyan,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (canOpenTicket) ...[
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 48,
                            width: 48,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                minimumSize: const Size(44, 44),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                side: BorderSide(
                                  color: vm.hasValidTicketUrl
                                      ? AppColors.primaryPurple
                                      : AppColors.cardBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () => _showTicketLinkInfo(
                                context,
                                vm,
                                currentEvent,
                              ),
                              child: Icon(
                                Icons.link,
                                size: 18,
                                color: vm.hasValidTicketUrl
                                    ? AppColors.primaryPurple
                                    : AppColors.secondaryText,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: canOpenTicket
                                  ? AppColors.primaryGradient
                                  : null,
                              color: canOpenTicket
                                  ? null
                                  : AppColors.searchBackground,
                              borderRadius: BorderRadius.circular(14),
                              border: canOpenTicket
                                  ? null
                                  : Border.all(color: AppColors.cardBorder),
                              boxShadow: canOpenTicket
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primaryPurple
                                            .withValues(alpha: 0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                disabledBackgroundColor: Colors.transparent,
                                disabledForegroundColor: AppColors.secondaryText,
                                minimumSize: const Size(0, 48),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed:
                                  (!canOpenTicket || vm.isLaunchingTicketUrl)
                                      ? null
                                      : () => _handleOpenTicketUrl(
                                            context,
                                            vm,
                                            currentEvent,
                                          ),
                              child: vm.isLaunchingTicketUrl
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isCancelled
                                              ? Icons.event_busy
                                              : (isSoldOut
                                                  ? Icons.block
                                                  : Icons.confirmation_number),
                                          color: canOpenTicket
                                              ? Colors.white
                                              : AppColors.secondaryText,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            isCancelled
                                                ? 'Event Cancelled'
                                                : (isSoldOut
                                                    ? 'Sold Out'
                                                    : 'Get Tickets'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: canOpenTicket
                                                  ? Colors.white
                                                  : AppColors.secondaryText,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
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
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Lightweight fallback [EventRepository] used only when [EventDetailScreen] is
/// launched with an already-loaded [EventModel] in a test widget tree that does
/// not provide [EventRepository].
class _SuppliedEventFallbackRepository implements EventRepository {
  final EventModel _suppliedEvent;

  _SuppliedEventFallbackRepository(this._suppliedEvent);

  @override
  Future<EventModel?> getEventById(String eventId) async =>
      eventId == _suppliedEvent.eventId ? _suppliedEvent : null;

  @override
  Future<bool> toggleBookmark(String eventId) async =>
      !_suppliedEvent.isBookmarked;

  @override
  Future<Set<String>> getBookmarkedEventIds() async =>
      _suppliedEvent.isBookmarked ? {_suppliedEvent.eventId} : const {};

  @override
  Future<List<EventModel>> getPublishedEvents() async => [_suppliedEvent];

  @override
  Future<EventModel> createEvent(EventModel event, {bool isDraft = false}) =>
      throw UnimplementedError();

  @override
  Future<EventModel> updateEvent(EventModel event) =>
      throw UnimplementedError();

  @override
  Future<EventModel> publishDraft(String eventId) =>
      throw UnimplementedError();

  @override
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  }) async =>
      const [];
}
