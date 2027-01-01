import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'comment_reply_screen.dart';
import 'question_answer_screen.dart';

enum InteractionType { comment, question }

class FanInteractionModel {
  final String id;
  final String fanName;
  final String username;
  final String avatarUrl;
  final String content;
  final String relatedSongOrPost;
  final String dateTime;
  final InteractionType type;
  bool isAnswered;
  final List<String> repliesOrAnswers;

  FanInteractionModel({
    required this.id,
    required this.fanName,
    required this.username,
    required this.avatarUrl,
    required this.content,
    required this.relatedSongOrPost,
    required this.dateTime,
    required this.type,
    this.isAnswered = false,
    List<String>? repliesOrAnswers,
  }) : repliesOrAnswers = repliesOrAnswers ?? [];

  static FanInteractionModel get defaultSample => FanInteractionModel(
        id: '1',
        fanName: 'Aayush Sharma',
        username: '@aayush',
        avatarUrl: AppAssets.danielCaesar,
        content: 'Your new song has been on repeat all day!',
        relatedSongOrPost: 'Midnight Dreams',
        dateTime: '2 hours ago',
        type: InteractionType.comment,
        isAnswered: false,
      );
}

class ArtistFanInteractionsScreen extends StatefulWidget {
  const ArtistFanInteractionsScreen({super.key});

  @override
  State<ArtistFanInteractionsScreen> createState() => _ArtistFanInteractionsScreenState();
}

class _ArtistFanInteractionsScreenState extends State<ArtistFanInteractionsScreen> {
  String _selectedFilter = 'All'; // 'All', 'Comments', 'Questions'

  final List<FanInteractionModel> _interactions = [
    FanInteractionModel(
      id: '1',
      fanName: 'Aayush Sharma',
      username: '@aayush',
      avatarUrl: AppAssets.danielCaesar,
      content: 'Your new song has been on repeat all day!',
      relatedSongOrPost: 'Midnight Dreams',
      dateTime: '2 hours ago',
      type: InteractionType.comment,
      isAnswered: false,
    ),
    FanInteractionModel(
      id: '2',
      fanName: 'Sita Rai',
      username: '@sita',
      avatarUrl: AppAssets.sza,
      content: 'What inspired you to write this song?',
      relatedSongOrPost: 'Midnight Dreams',
      dateTime: '5 hours ago',
      type: InteractionType.question,
      isAnswered: false,
    ),
    FanInteractionModel(
      id: '3',
      fanName: 'Liam Vance',
      username: '@liam_beats',
      avatarUrl: AppAssets.danielCaesar,
      content: 'The bass drop at 2:14 in the new remix is absolute perfection.',
      relatedSongOrPost: 'Midnight Rain',
      dateTime: 'Yesterday',
      type: InteractionType.comment,
      isAnswered: true,
      repliesOrAnswers: ['Artist: Thanks Liam! We spent hours tweaking that sub-bass.'],
    ),
    FanInteractionModel(
      id: '4',
      fanName: 'Maya Lin',
      username: '@mayalin',
      avatarUrl: AppAssets.lanaDelRey,
      content: 'Will you be performing this live on the upcoming European tour?',
      relatedSongOrPost: 'World Tour 2025',
      dateTime: '2 days ago',
      type: InteractionType.question,
      isAnswered: false,
    ),
    FanInteractionModel(
      id: '5',
      fanName: 'Rohan Karki',
      username: '@rohan_k',
      avatarUrl: AppAssets.theWeekend,
      content: 'The lyrics on the second verse hit right in the feels. Thank you for this masterpiece.',
      relatedSongOrPost: 'Eclipse',
      dateTime: '3 days ago',
      type: InteractionType.comment,
      isAnswered: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Calculate statistics
    final totalComments = _interactions.where((i) => i.type == InteractionType.comment).length;
    final unansweredQuestions = _interactions.where((i) => i.type == InteractionType.question && !i.isAnswered).length;

    // Filter interactions based on selected tab
    final filteredList = _interactions.where((item) {
      if (_selectedFilter == 'Comments') return item.type == InteractionType.comment;
      if (_selectedFilter == 'Questions') return item.type == InteractionType.question;
      return true; // 'All'
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.primaryText, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Column(
                    children: const [
                      Text(
                        'Fan Interactions',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Connect with your music community.',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryPurple, width: 1),
                    ),
                    child: const Text(
                      'ARTIST',
                      style: TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Statistics Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Comments',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Icon(Icons.comment_outlined, color: AppColors.accentCyan, size: 18),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            totalComments.toString(),
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Unanswered Qs',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Icon(Icons.help_outline, color: AppColors.primaryPink, size: 18),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            unansweredQuestions.toString(),
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Poll Results Navigation Banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.artistPollResults),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryPurple.withValues(alpha: 0.25),
                        AppColors.cardBackground,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.poll_rounded, color: AppColors.accentCyan, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Poll Results & Fan Summary',
                              style: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'View vote breakdown, percentages & response summaries',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.primaryPurple, size: 20),
                    ],
                  ),
                ),
              ),
            ),

            // Filter Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: ['All', 'Comments', 'Questions'].map((tab) {
                  final isSelected = _selectedFilter == tab;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(tab),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedFilter = tab;
                        });
                      },
                      selectedColor: AppColors.primaryPurple,
                      backgroundColor: AppColors.cardBackground,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.secondaryText,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Interaction List
            Expanded(
              child: filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inbox_outlined, size: 64, color: AppColors.secondaryText),
                          const SizedBox(height: 16),
                          const Text(
                            'No interactions found',
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Check back later for new comments and questions from fans.',
                            style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        final isComment = item.type == InteractionType.comment;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Row: Fan Info & Type badge
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundImage: AssetImage(item.avatarUrl),
                                    backgroundColor: AppColors.avatarPlaceholder,
                                    onBackgroundImageError: (e, s) {},
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.fanName,
                                          style: const TextStyle(
                                            color: AppColors.primaryText,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.username,
                                          style: const TextStyle(
                                            color: AppColors.secondaryText,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isComment
                                          ? AppColors.accentCyan.withValues(alpha: 0.2)
                                          : AppColors.primaryPink.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isComment ? AppColors.accentCyan : AppColors.primaryPink,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      isComment ? 'Comment' : 'Question',
                                      style: TextStyle(
                                        color: isComment ? AppColors.accentCyan : AppColors.primaryPink,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Content (Comment or Question text)
                              Text(
                                item.content,
                                style: const TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Related song/post banner & date
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.music_note, color: AppColors.primaryPurple, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        item.relatedSongOrPost,
                                        style: const TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    item.dateTime,
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),

                              // If previously answered / replied preview
                              if (item.repliesOrAnswers.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.cardBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.reply, color: AppColors.primaryPurple, size: 14),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.repliesOrAnswers.last,
                                          style: const TextStyle(
                                            color: AppColors.secondaryText,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 12),
                              const Divider(color: AppColors.cardBorder, height: 1),
                              const SizedBox(height: 10),

                              // Action Button (Reply / Answer)
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    if (isComment) {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => CommentReplyScreen(interaction: item),
                                        ),
                                      );
                                      if (result == true) {
                                        setState(() {});
                                      }
                                    } else {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => QuestionAnswerScreen(interaction: item),
                                        ),
                                      );
                                      if (result == true) {
                                        setState(() {});
                                      }
                                    }
                                  },
                                  icon: Icon(
                                    isComment ? Icons.reply : Icons.question_answer_outlined,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    isComment
                                        ? (item.repliesOrAnswers.isEmpty ? 'Reply' : 'View / Reply')
                                        : (item.isAnswered ? 'View Answer' : 'Answer'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: item.isAnswered || item.repliesOrAnswers.isNotEmpty
                                        ? AppColors.primaryPurple
                                        : AppColors.primaryPink,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
