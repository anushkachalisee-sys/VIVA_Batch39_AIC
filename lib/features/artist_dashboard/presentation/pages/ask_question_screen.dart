import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/gradient_button.dart';

/// Screen implementing US36 – Ask a Question (Third screen of US36 Fan Questions feature).
///
/// Features:
/// - App bar with back navigation, title "Ask a question", and Artist badge
/// - Artist information card ("ARTIST Q&A" / "Question for Luna Rae", Luna Rae avatar)
/// - Question input section with multi-line field, placeholder, and live character counter (max 250 chars)
/// - Topic selector (Music, Live shows, Behind the scenes)
/// - Posting publicly identity tile ("Posting publicly as Maya S.")
/// - Real-time question preview card updating live as the user types
/// - Question guidelines card ("Before you post")
/// - Full-width purple gradient submit button ("Post question") with validation, loading indicator, and success feedback
class AskQuestionScreen extends StatefulWidget {
  const AskQuestionScreen({super.key});

  @override
  State<AskQuestionScreen> createState() => _AskQuestionScreenState();
}

class _AskQuestionScreenState extends State<AskQuestionScreen> {
  final TextEditingController _questionController = TextEditingController();
  String _selectedTopic = 'Music';
  bool _isSubmitting = false;

  final List<String> _topics = ['Music', 'Live shows', 'Behind the scenes'];

  @override
  void initState() {
    super.initState();
    _questionController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _questionController.removeListener(_onTextChanged);
    _questionController.dispose();
    super.dispose();
  }

  void _handleBack() {
    FocusScope.of(context).unfocus();
    Navigator.maybePop(context);
  }

  bool get _isInputValid {
    final text = _questionController.text.trim();
    return text.isNotEmpty && text.length <= 250;
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    final text = _questionController.text.trim();
    if (text.isEmpty) {
      AppNotifications.showError('Please enter a question.');
      return;
    }
    if (text.length > 250) {
      AppNotifications.showError('Question exceeds 250 characters limit.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _questionController.clear();
    });

    await AppNotifications.showSuccess(
        'Your question has been sent to Luna Rae!');
    if (!mounted) return;

    if (Navigator.canPop(context)) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textLength = _questionController.text.length;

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
                // A. App Bar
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
                          'Ask a question',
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
                                    Icons.chat_bubble_outline_rounded,
                                    color: AppColors.primaryPurple,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'ARTIST Q&A',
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
                                        image:
                                            AssetImage(AppAssets.lanaDelRey),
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
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Question for Luna Rae',
                                          style: TextStyle(
                                            color: AppColors.primaryText,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Your question will appear in the public Q&A.',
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
                        const SizedBox(height: 18),

                        // C. Question Input Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Your question',
                              style: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '$textLength/250',
                              style: TextStyle(
                                color: textLength > 250
                                    ? AppColors.error
                                    : AppColors.secondaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _questionController,
                          maxLength: 250,
                          maxLines: 4,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: AppColors.primaryPurple,
                          decoration: InputDecoration(
                            hintText:
                                'What was the first song you wrote for the new EP, and did it change much before release?',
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
                        ),
                        const SizedBox(height: 14),

                        // Topic selection (Optional)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Topic',
                              style: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Optional',
                              style: TextStyle(
                                color: AppColors.secondaryText
                                    .withValues(alpha: 0.7),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _topics.map((topic) {
                            final isSelected = _selectedTopic == topic;
                            return ChoiceChip(
                              label: Text(topic),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _selectedTopic = topic;
                                });
                              },
                              selectedColor: AppColors.primaryPurple,
                              backgroundColor: AppColors.cardBackground,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppColors.primaryText
                                    : AppColors.secondaryText,
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.primaryPurple
                                      : AppColors.cardBorder,
                                ),
                              ),
                              showCheckmark: false,
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        // Posting publicly info tile
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.edit_rounded,
                                color: AppColors.secondaryText,
                                size: 16,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Posting publicly as Maya S.',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // E. Preview Section (Live preview card)
                        const Text(
                          'Question preview',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primaryPurple
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(
                                    Icons.remove_red_eye_outlined,
                                    color: AppColors.primaryPurple,
                                    size: 14,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Live Preview',
                                    style: TextStyle(
                                      color: AppColors.primaryPurple,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _questionController.text.trim().isEmpty
                                    ? 'Your question preview will appear here as you type...'
                                    : _questionController.text.trim(),
                                style: TextStyle(
                                  color: _questionController.text
                                          .trim()
                                          .isEmpty
                                      ? AppColors.searchHint
                                      : AppColors.primaryText,
                                  fontSize: 13.5,
                                  fontStyle: _questionController.text
                                          .trim()
                                          .isEmpty
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // D. Question guidelines card ("Before you post")
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.secondaryText,
                                size: 18,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Before you post',
                                      style: TextStyle(
                                        color: AppColors.primaryText,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Keep it respectful and don\'t share private information.',
                                      style: TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 12,
                                        height: 1.3,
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

                // F. Submit Button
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
                    text: 'Post question',
                    isLoading: _isSubmitting,
                    onPressed: _isInputValid ? _handleSubmit : null,
                    icon: const Icon(
                      Icons.send_rounded,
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
