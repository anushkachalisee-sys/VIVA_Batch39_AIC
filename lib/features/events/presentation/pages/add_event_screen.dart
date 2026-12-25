import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/custom_dropdown_field.dart';
import 'package:viva/core/widgets/custom_text_field.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/artist_dashboard/presentation/widgets/publishing_media_card.dart';
import 'package:viva/features/events/presentation/providers/artist_event_provider.dart';

/// Add Event Screen for Artists (US38).
/// Allows artists to configure event details, cover image, dates, times,
/// venue, ticket pricing, and booking URL.
class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _venueController;
  late final TextEditingController _priceController;
  late final TextEditingController _capacityController;
  late final TextEditingController _bookingUrlController;

  late ArtistEventProvider _provider;
  bool _isProviderBound = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _venueController = TextEditingController();
    _priceController = TextEditingController();
    _capacityController = TextEditingController();
    _bookingUrlController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isProviderBound) return;
    _provider = context.read<ArtistEventProvider>();
    _titleController.text = _provider.eventTitle;
    _descriptionController.text = _provider.description;
    _venueController.text = _provider.venue;
    _priceController.text = _provider.ticketPrice > 0 ? _provider.ticketPrice.toInt().toString() : '';
    _capacityController.text = _provider.capacity.toString();
    _bookingUrlController.text = _provider.bookingUrl;
    _isProviderBound = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    _priceController.dispose();
    _capacityController.dispose();
    _bookingUrlController.dispose();
    super.dispose();
  }

  void _openCoverPicker() {
    FocusScope.of(context).unfocus();
    PublishingMediaPickerSheet.show(
      context,
      title: 'Event cover',
      subtitle: 'Choose recommended 1600 × 900 cover image (JPG or PNG):',
      selectedPath: _provider.coverImagePath,
      onImageSelected: (path) {
        _provider.setCoverImagePath(path);
        AppNotifications.showSuccess('Event cover updated.');
      },
      onClearMedia: () {
        _provider.setCoverImagePath(null);
        AppNotifications.showInfo('Event cover removed.');
      },
    );
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: _provider.eventDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primaryPurple,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _provider.setEventDate(picked);
    }
  }

  Future<void> _pickStartTime() async {
    FocusScope.of(context).unfocus();
    final picked = await showTimePicker(
      context: context,
      initialTime: _provider.startTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primaryPurple,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _provider.setStartTime(picked);
    }
  }

  Future<void> _pickEndTime() async {
    FocusScope.of(context).unfocus();
    final picked = await showTimePicker(
      context: context,
      initialTime: _provider.endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primaryPurple,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _provider.setEndTime(picked);
    }
  }

  void _handleSaveDraft() {
    FocusScope.of(context).unfocus();
    _provider.saveDraft();
    AppNotifications.showSuccess('Event draft saved successfully.');
  }

  void _handlePreview() {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      AppNotifications.showError('Please fix the errors before previewing.');
      return;
    }

    final startMin = _provider.startTime.hour * 60 + _provider.startTime.minute;
    final endMin = _provider.endTime.hour * 60 + _provider.endTime.minute;
    if (endMin <= startMin) {
      AppNotifications.showError('End time must be later than start time.');
      return;
    }

    if (_provider.ticketType == 'Paid') {
      final price = double.tryParse(_priceController.text) ?? 0.0;
      if (price <= 0) {
        AppNotifications.showError('Ticket price must be greater than zero for paid events.');
        return;
      }
      _provider.setTicketPrice(price);
    }

    Navigator.pushNamed(context, AppRoutes.eventPreview);
  }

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
                            'Add Event',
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
                    // Sub-header / Step indicator
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.bolt, color: AppColors.accentCyan, size: 16),
                              SizedBox(width: 6),
                              Text(
                                '01 EVENT DETAILS',
                                style: TextStyle(
                                  color: AppColors.accentCyan,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'Step 1 of 2',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Form Content
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Event Cover Card
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryPurple.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.primaryPurple.withValues(alpha: 0.42),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: _openCoverPicker,
                                      child: Container(
                                        width: 68,
                                        height: 68,
                                        decoration: BoxDecoration(
                                          color: AppColors.searchBackground,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: provider.coverImagePath != null
                                                ? AppColors.secondaryText.withValues(alpha: 0.7)
                                                : AppColors.primaryPurple.withValues(alpha: 0.45),
                                            width: 1.5,
                                          ),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: provider.coverImagePath != null
                                            ? Image.asset(
                                                provider.coverImagePath!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (c, e, s) => const Icon(Icons.image, color: AppColors.secondaryText),
                                              )
                                            : const Icon(Icons.add_photo_alternate_rounded, color: AppColors.secondaryText),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Event cover',
                                            style: TextStyle(
                                              color: AppColors.primaryText,
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          const Text(
                                            'JPG or PNG • Recommended 1600 × 900',
                                            style: TextStyle(
                                              color: AppColors.secondaryText,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          GestureDetector(
                                            onTap: _openCoverPicker,
                                            child: Text(
                                              provider.coverImagePath != null ? 'Replace cover' : 'Upload cover',
                                              style: const TextStyle(
                                                color: AppColors.accentCyan,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Event Title
                              CustomTextField(
                                controller: _titleController,
                                labelText: 'Event title *',
                                hintText: 'Luna Rae — Live in Kathmandu',
                                onChanged: provider.setEventTitle,
                                validator: (v) => v == null || v.trim().isEmpty ? 'Event title is required' : null,
                              ),
                              const SizedBox(height: 16),

                              // Event Type & Date Row
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomDropdownField(
                                      label: 'Event type *',
                                      hintText: 'Select type',
                                      value: provider.eventType,
                                      items: const ['Concert', 'Festival', 'Music Show', 'Live Music'],
                                      onChanged: (val) {
                                        if (val != null) provider.setEventType(val);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Date *',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        GestureDetector(
                                          onTap: _pickDate,
                                          child: Container(
                                            height: 52,
                                            padding: const EdgeInsets.symmetric(horizontal: 14),
                                            decoration: BoxDecoration(
                                              color: AppColors.inputBackground,
                                              borderRadius: BorderRadius.circular(18),
                                              border: Border.all(color: AppColors.inputBorder),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  provider.formattedDate,
                                                  style: const TextStyle(color: AppColors.primaryText, fontSize: 14),
                                                ),
                                                const Icon(Icons.calendar_today_rounded, color: AppColors.accentCyan, size: 18),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Start Time & End Time Row
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Start time *',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        GestureDetector(
                                          onTap: _pickStartTime,
                                          child: Container(
                                            height: 52,
                                            padding: const EdgeInsets.symmetric(horizontal: 14),
                                            decoration: BoxDecoration(
                                              color: AppColors.inputBackground,
                                              borderRadius: BorderRadius.circular(18),
                                              border: Border.all(color: AppColors.inputBorder),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  provider.formattedStartTime,
                                                  style: const TextStyle(color: AppColors.primaryText, fontSize: 14),
                                                ),
                                                const Icon(Icons.access_time_rounded, color: AppColors.accentCyan, size: 18),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'End time *',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        GestureDetector(
                                          onTap: _pickEndTime,
                                          child: Container(
                                            height: 52,
                                            padding: const EdgeInsets.symmetric(horizontal: 14),
                                            decoration: BoxDecoration(
                                              color: AppColors.inputBackground,
                                              borderRadius: BorderRadius.circular(18),
                                              border: Border.all(color: AppColors.inputBorder),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  provider.formattedEndTime,
                                                  style: const TextStyle(color: AppColors.primaryText, fontSize: 14),
                                                ),
                                                const Icon(Icons.access_time_rounded, color: AppColors.accentCyan, size: 18),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Times are shown in Nepal Time (GMT+5:45).',
                                style: TextStyle(color: AppColors.secondaryText, fontSize: 11.5),
                              ),
                              const SizedBox(height: 16),

                              // Description
                              CustomTextField(
                                controller: _descriptionController,
                                labelText: 'Description *',
                                hintText: 'Describe the event, lineup, or performance details...',
                                maxLines: 4,
                                onChanged: provider.setDescription,
                                validator: (v) => v == null || v.trim().isEmpty ? 'Description is required' : null,
                              ),
                              const SizedBox(height: 16),

                              // Venue
                              CustomTextField(
                                controller: _venueController,
                                labelText: 'Venue *',
                                hintText: 'Hyatt Regency, Kathmandu',
                                suffixIcon: const Icon(Icons.location_on_rounded, color: AppColors.accentCyan, size: 20),
                                onChanged: provider.setVenue,
                                validator: (v) => v == null || v.trim().isEmpty ? 'Venue is required' : null,
                              ),
                              const SizedBox(height: 16),

                              // Ticket Type, Price, Capacity Row
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomDropdownField(
                                      label: 'Ticket type *',
                                      hintText: 'Paid',
                                      value: provider.ticketType,
                                      items: const ['Paid', 'Free'],
                                      onChanged: (val) {
                                        if (val != null) {
                                          provider.setTicketType(val);
                                          if (val == 'Free') {
                                            _priceController.text = '0';
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  if (provider.ticketType == 'Paid') ...[
                                    Expanded(
                                      child: CustomTextField(
                                        controller: _priceController,
                                        labelText: 'Ticket price *',
                                        hintText: '2500',
                                        keyboardType: TextInputType.number,
                                        onChanged: (v) {
                                          final price = double.tryParse(v) ?? 0.0;
                                          provider.setTicketPrice(price);
                                        },
                                        validator: (v) {
                                          if (provider.ticketType == 'Paid') {
                                            if (v == null || v.trim().isEmpty) return 'Price required';
                                            final p = double.tryParse(v);
                                            if (p == null || p <= 0) return 'Must be > 0';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                  ],
                                  Expanded(
                                    child: CustomTextField(
                                      controller: _capacityController,
                                      labelText: 'Capacity',
                                      hintText: '300',
                                      keyboardType: TextInputType.number,
                                      onChanged: (v) {
                                        final cap = int.tryParse(v) ?? 300;
                                        provider.setCapacity(cap);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Booking URL
                              CustomTextField(
                                controller: _bookingUrlController,
                                labelText: 'Booking URL *',
                                hintText: 'https://tickets.example.com/luna-rae',
                                suffixIcon: const Icon(Icons.open_in_new_rounded, color: AppColors.accentCyan, size: 20),
                                onChanged: provider.setBookingUrl,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Booking URL is required';
                                  if (!v.startsWith('http://') && !v.startsWith('https://')) {
                                    return 'Enter a valid URL starting with http:// or https://';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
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
                                onPressed: _handleSaveDraft,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.cardBackground,
                                  foregroundColor: AppColors.primaryText,
                                  side: const BorderSide(color: AppColors.cardBorder),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Save Draft',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GradientButton(
                              text: 'Preview Event',
                              height: 48,
                              onPressed: _handlePreview,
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
