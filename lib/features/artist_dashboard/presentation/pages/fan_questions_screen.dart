import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/gradient_button.dart';

/// Data model representing a community fan question.
class FanQuestionItem {
  final String id;
  final String questionText;
  final String authorName;
  final String timeAgo;
  int votes;
  final bool isAnswered;
  final String? artistAnswer;
  final bool isMyQuestion;
  bool isUpvoted;

  FanQuestionItem({
    required this.id,
    required this.questionText,
    required this.authorName,
    required this.timeAgo,
    required this.votes,
    required this.isAnswered,
    this.artistAnswer,
    this.isMyQuestion = false,
    this.isUpvoted = false,
  });
}

/// Screen implementing US36 – Fan Questions (Second screen of US36).
///
/// Features:
/// - App bar with title "Fan questions"
/// - Artist information card ("ARTIST Q&A", Luna Rae avatar)
/// - Filter tabs: All, Answered, My questions
/// - Sorting control: Top / Newest
/// - Community questions list with reusable question cards and voting interaction
/// - "Ask a question" bottom action button with bottom sheet composer
class FanQuestionsScreen extends StatefulWidget {
  const FanQuestionsScreen({super.key});

  @override
  State<FanQuestionsScreen> createState() => _FanQuestionsScreenState();
}

class _FanQuestionsScreenState extends State<FanQuestionsScreen> {
  String _selectedFilter = 'All'; // 'All', 'Answered', 'My questions'
  String _selectedSort = 'Top'; // 'Top', 'Newest'

  final List<FanQuestionItem> _questions = [
    FanQuestionItem(
      id: '1',
      questionText: 'Will you play Midnight Drive at Purple Haze?',
      authorName: 'Maya S.',
      timeAgo: '2h ago',
      votes: 28,
      isAnswered: true,
      artistAnswer:
          "It's on the shortlist! I'm letting the setlist poll decide the opener.",
    ),
    FanQuestionItem(
      id: '2',
      questionText: 'What inspired the lyrics on After the Rain?',
      authorName: 'Kabi N.',
      timeAgo: '4h ago',
      votes: 16,
      isAnswered: false,
    ),
    FanQuestionItem(
      id: '3',
      questionText: 'Any plans for an acoustic version of Slow Lights?',
      authorName: 'Rhea D.',
      timeAgo: 'Yesterday',
      votes: 9,
      isAnswered: false,
    ),
  ];

  void _handleBack() {
    FocusScope.of(context).unfocus();
    Navigator.maybePop(context);
  }

  void _toggleVote(FanQuestionItem question) {
    setState(() {
      if (question.isUpvoted) {
        question.votes -= 1;
        question.isUpvoted = false;
      } else {
        question.votes += 1;
        question.isUpvoted = true;
      }
    });
  }

  void _openAskQuestionSheet() {
    final TextEditingController questionController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ask Luna Rae a question',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Ask about the music or the upcoming Kathmandu show.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: questionController,
                maxLines: 3,
                maxLength: 150,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 14,
                ),
                cursorColor: AppColors.primaryPurple,
                decoration: InputDecoration(
                  hintText: 'Type your question here...',
                  hintStyle: const TextStyle(
                    color: AppColors.searchHint,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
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
              const SizedBox(height: 16),
              GradientButton(
                text: 'Submit question',
                onPressed: () {
                  final text = questionController.text.trim();
                  if (text.isEmpty) {
                    AppNotifications.showError('Please enter a question.');
                    return;
                  }
                  setState(() {
                    _questions.insert(
                      0,
                      FanQuestionItem(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        questionText: text,
                        authorName: 'You',
                        timeAgo: 'Just now',
                        votes: 1,
                        isAnswered: false,
                        isMyQuestion: true,
                        isUpvoted: true,
                      ),
                    );
                    _selectedFilter = 'My questions';
                  });
                  Navigator.pop(context);
                  AppNotifications.showSuccess('Your question has been posted!');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  List<FanQuestionItem> get _filteredAndSortedQuestions {
    List<FanQuestionItem> list = List.from(_questions);

    // Filter
    if (_selectedFilter == 'Answered') {
      list = list.where((q) => q.isAnswered).toList();
    } else if (_selectedFilter == 'My questions') {
      list = list.where((q) => q.isMyQuestion).toList();
    }

    // Sort
    if (_selectedSort == 'Top') {
      list.sort((a, b) => b.votes.compareTo(a.votes));
    } else {
      // Newest
      list.sort((a, b) => b.id.compareTo(a.id));
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final displayedQuestions = _filteredAndSortedQuestions;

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
                          'Fan questions',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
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
                                          'Ask Luna Rae',
                                          style: TextStyle(
                                            color: AppColors.primaryText,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Ask about the music or the upcoming Kathmandu show.',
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

                        // C & D. Filter Tabs & Sorting Option
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Filter Tabs
                            Row(
                              children: ['All', 'Answered', 'My questions']
                                  .map((tab) {
                                final isSelected = _selectedFilter == tab;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(tab),
                                    selected: isSelected,
                                    onSelected: (_) {
                                      setState(() {
                                        _selectedFilter = tab;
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
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 0),
                                  ),
                                );
                              }).toList(),
                            ),

                            // Sorting Option
                            PopupMenuButton<String>(
                              initialValue: _selectedSort,
                              onSelected: (sort) {
                                setState(() {
                                  _selectedSort = sort;
                                });
                              },
                              color: AppColors.cardBackground,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(
                                    color: AppColors.cardBorder),
                              ),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'Top',
                                  child: Text('Top',
                                      style: TextStyle(
                                          color: AppColors.primaryText,
                                          fontSize: 13)),
                                ),
                                const PopupMenuItem(
                                  value: 'Newest',
                                  child: Text('Newest',
                                      style: TextStyle(
                                          color: AppColors.primaryText,
                                          fontSize: 13)),
                                ),
                              ],
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 6),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.sort_rounded,
                                        color: AppColors.secondaryText,
                                        size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      _selectedSort,
                                      style: const TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Section Title & Count
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Community questions',
                              style: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${displayedQuestions.length} questions',
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // E. Community Questions List
                        if (displayedQuestions.isEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(32),
                            alignment: Alignment.center,
                            child: const Text(
                              'No questions found.',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ] else ...[
                          ...displayedQuestions.map((question) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FanQuestionCard(
                                question: question,
                                onVote: () => _toggleVote(question),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                ),

                // F. Bottom Action Button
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
                    text: 'Ask a question',
                    onPressed: _openAskQuestionSheet,
                    icon: const Icon(
                      Icons.add_rounded,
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

/// Reusable question card widget matching the VIVA design.
class FanQuestionCard extends StatelessWidget {
  final FanQuestionItem question;
  final VoidCallback onVote;

  const FanQuestionCard({
    super.key,
    required this.question,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vote Button / Badge
          GestureDetector(
            onTap: onVote,
            child: Container(
              width: 38,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: question.isUpvoted
                    ? AppColors.primaryPurple.withValues(alpha: 0.25)
                    : AppColors.unselectedChip,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: question.isUpvoted
                      ? AppColors.primaryPurple
                      : AppColors.cardBorder,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: AppColors.secondaryText,
                    size: 18,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${question.votes}',
                    style: TextStyle(
                      color: question.isUpvoted
                          ? AppColors.primaryText
                          : AppColors.secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Question Details & Status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.questionText,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${question.authorName} · ${question.timeAgo}',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),

                // Answer Status / Artist Answer Box
                if (question.isAnswered && question.artistAnswer != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primaryPurple.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.check_rounded,
                              color: AppColors.primaryPurple,
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Answered by Luna Rae',
                              style: TextStyle(
                                color: AppColors.primaryPurple,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          question.artistAnswer!,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12.5,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const Text(
                    'Awaiting answer',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
