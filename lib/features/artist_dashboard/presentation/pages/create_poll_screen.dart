import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/gradient_button.dart';

/// Screen implementing US36 – Create a Poll.
///
/// Allows artists to create a fan poll with:
/// - Custom poll question (max 120 chars)
/// - 2 to 4 answer options (with add/remove and duplicate validation)
/// - Poll duration settings (1 day, 3 days, 7 days)
/// - Votes per fan configuration (One vote)
/// - Frontend validation and publishing confirmation feedback
class CreatePollScreen extends StatefulWidget {
  const CreatePollScreen({super.key});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionController;

  // Initially 3 options as per specs:
  // 1. After the Rain
  // 2. Midnight Drive
  // 3. Slow Lights
  final List<TextEditingController> _optionControllers = [
    TextEditingController(text: 'After the Rain'),
    TextEditingController(text: 'Midnight Drive'),
    TextEditingController(text: 'Slow Lights'),
  ];

  String _pollDuration = '3 days';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _questionController =
        TextEditingController(text: 'Which song should open my Kathmandu set?');
    _questionController.addListener(_onFormChanged);
    for (var controller in _optionControllers) {
      controller.addListener(_onFormChanged);
    }
  }

  void _onFormChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _questionController.removeListener(_onFormChanged);
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.removeListener(_onFormChanged);
      controller.dispose();
    }
    super.dispose();
  }

  void _handleBack() {
    FocusScope.of(context).unfocus();
    Navigator.maybePop(context);
  }

  void _addOption() {
    if (_optionControllers.length >= 4) {
      AppNotifications.showError('Maximum of 4 options allowed.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      final newController = TextEditingController();
      newController.addListener(_onFormChanged);
      _optionControllers.add(newController);
    });
  }

  void _removeOption(int index) {
    if (_optionControllers.length <= 2) {
      AppNotifications.showError('Minimum of 2 options required.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      final removed = _optionControllers.removeAt(index);
      removed.removeListener(_onFormChanged);
      removed.dispose();
    });
  }

  bool get _isFormValid {
    final question = _questionController.text.trim();
    if (question.isEmpty || question.length > 120) return false;

    // Check valid non-empty options count (at least 2)
    final validOptions = _optionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (validOptions.length < 2) return false;

    // Check for duplicates
    final uniqueOptions = validOptions.toSet();
    if (uniqueOptions.length != validOptions.length) return false;

    return true;
  }

  void _showDurationPicker() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Poll Duration',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...['1 day', '3 days', '7 days'].map((duration) {
                final isSelected = _pollDuration == duration;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    duration,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.primaryPurple
                          : AppColors.primaryText,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_rounded,
                          color: AppColors.primaryPurple)
                      : null,
                  onTap: () {
                    setState(() {
                      _pollDuration = duration;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handlePublish() async {
    FocusScope.of(context).unfocus();

    // Validate duplicates and non-empty options
    final texts = _optionControllers.map((c) => c.text.trim()).toList();
    final nonQueryTexts = texts.where((t) => t.isNotEmpty).toList();
    if (nonQueryTexts.length < 2) {
      AppNotifications.showError('Please provide at least 2 answer options.');
      return;
    }
    if (nonQueryTexts.toSet().length != nonQueryTexts.length) {
      AppNotifications.showError('Answer options must be unique.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });

    await AppNotifications.showSuccess('Poll published to your artist page!');
    if (!mounted) return;

    if (Navigator.canPop(context)) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final questionLength = _questionController.text.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Top radial purple glow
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
                // A. App bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 20, 10),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _handleBack,
                        tooltip: 'Back',
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.primaryText,
                          size: 22,
                        ),
                        padding: const EdgeInsets.all(6),
                        constraints: const BoxConstraints(
                            minWidth: 36, minHeight: 36),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Create a poll',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Text(
                          'Artist',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // B. Artist information card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.bar_chart_rounded,
                                      color: AppColors.primaryPurple,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ARTIST STUDIO',
                                      style: TextStyle(
                                        color: AppColors.secondaryText
                                            .withValues(alpha: 0.9),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        image: const DecorationImage(
                                          image: AssetImage(
                                              AppAssets.lanaDelRey),
                                          fit: BoxFit.cover,
                                        ),
                                        border: Border.all(
                                          color: AppColors.primaryPurple
                                              .withValues(alpha: 0.5),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Post as Luna Rae',
                                            style: TextStyle(
                                              color: AppColors.primaryText,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Let fans vote on your next setlist.',
                                            style: TextStyle(
                                              color: AppColors.secondaryText,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // C. Poll question
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Poll question',
                                style: TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '$questionLength/120',
                                style: TextStyle(
                                  color: questionLength > 120
                                      ? AppColors.error
                                      : AppColors.secondaryText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _questionController,
                            maxLength: 120,
                            maxLines: 2,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            cursorColor: AppColors.primaryPurple,
                            decoration: InputDecoration(
                              hintText:
                                  'Which song should open my Kathmandu set?',
                              hintStyle: const TextStyle(
                                color: AppColors.searchHint,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                              counterText: '',
                              filled: true,
                              fillColor: AppColors.cardBackground,
                              contentPadding: const EdgeInsets.all(14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: AppColors.cardBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: AppColors.cardBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryPurple,
                                  width: 1.4,
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Poll question is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // D. Answer options
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Answer options',
                                style: TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Choose 2–4 options',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Numbered answer fields
                          ...List.generate(_optionControllers.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 48,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.unselectedChip,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      border: Border.all(
                                          color: AppColors.cardBorder),
                                    ),
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller:
                                          _optionControllers[index],
                                      style: const TextStyle(
                                        color: AppColors.primaryText,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      cursorColor: AppColors.primaryPurple,
                                      decoration: InputDecoration(
                                        hintText: 'Option ${index + 1}',
                                        hintStyle: const TextStyle(
                                          color: AppColors.searchHint,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        filled: true,
                                        fillColor: AppColors.cardBackground,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 14,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                              color: AppColors.cardBorder),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                              color: AppColors.cardBorder),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: AppColors.primaryPurple,
                                            width: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_optionControllers.length > 2) ...[
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: () => _removeOption(index),
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        color: AppColors.secondaryText,
                                        size: 18,
                                      ),
                                      tooltip: 'Remove option',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 36,
                                        minHeight: 36,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }),

                          // Add an option button
                          if (_optionControllers.length < 4) ...[
                            TextButton.icon(
                              onPressed: _addOption,
                              icon: const Icon(
                                Icons.add_rounded,
                                color: AppColors.primaryPurple,
                                size: 18,
                              ),
                              label: const Text(
                                'Add an option',
                                style: TextStyle(
                                  color: AppColors.primaryPurple,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                alignment: Alignment.centerLeft,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),

                          // E. Poll settings
                          const Text(
                            'Poll settings',
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: _showDurationPicker,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 14),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.schedule_rounded,
                                          color: AppColors.secondaryText,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 12),
                                        const Expanded(
                                          child: Text(
                                            'Poll duration',
                                            style: TextStyle(
                                              color: AppColors.primaryText,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          _pollDuration,
                                          style: const TextStyle(
                                            color: AppColors.primaryPurple,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: AppColors.secondaryText,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  color: AppColors.cardBorder
                                      .withValues(alpha: 0.8),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_rounded,
                                        color: AppColors.secondaryText,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 12),
                                      const Expanded(
                                        child: Text(
                                          'Votes per fan',
                                          style: TextStyle(
                                            color: AppColors.primaryText,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'One vote',
                                        style: TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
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
                    ),
                  ),
                ),

                // F. Bottom publish button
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
                  child: GradientButton(
                    text: 'Publish poll',
                    isLoading: _isSubmitting,
                    onPressed: _isFormValid ? _handlePublish : null,
                    icon: const Icon(
                      Icons.poll_rounded,
                      color: AppColors.primaryText,
                      size: 18,
                    ),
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
