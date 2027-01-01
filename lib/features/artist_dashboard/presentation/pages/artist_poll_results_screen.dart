import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_dashboard/data/models/poll_model.dart';

/// Screen implementing US48: Artist Poll Results & Response Summary UI.
///
/// Provides artists with:
/// - Poll Overview (Title, Question, Status, Total Votes, Options count, Duration).
/// - Visual Poll Results (Percentage progress bars, Vote counts, Winning option highlight).
/// - Response Summary (Total responses, Most popular option, Winning %, Participant count).
/// - Multi-poll navigation & filter by status (All, Active, Closed).
/// - Empty state handling when no results are available.
class ArtistPollResultsScreen extends StatefulWidget {
  final String? initialPollId;

  const ArtistPollResultsScreen({
    super.key,
    this.initialPollId,
  });

  @override
  State<ArtistPollResultsScreen> createState() =>
      _ArtistPollResultsScreenState();
}

class _ArtistPollResultsScreenState extends State<ArtistPollResultsScreen> {
  late List<PollModel> _allPolls;
  String _selectedFilter = 'All'; // 'All', 'Active', 'Closed'
  late int _selectedPollIndex;
  bool _forceEmptyState = false; // Toggle for testing empty state

  @override
  void initState() {
    super.initState();
    _allPolls = List.from(PollModel.samplePolls);
    _selectedPollIndex = 0;

    if (widget.initialPollId != null) {
      final idx = _allPolls.indexWhere((p) => p.id == widget.initialPollId);
      if (idx != -1) {
        _selectedPollIndex = idx;
      }
    }
  }

  List<PollModel> get _filteredPolls {
    if (_forceEmptyState) return [];
    if (_selectedFilter == 'Active') {
      return _allPolls.where((p) => p.isActive).toList();
    } else if (_selectedFilter == 'Closed') {
      return _allPolls.where((p) => !p.isActive).toList();
    }
    return _allPolls;
  }

  PollModel? get _currentPoll {
    final list = _filteredPolls;
    if (list.isEmpty) return null;
    if (_selectedPollIndex >= list.length) {
      _selectedPollIndex = 0;
    }
    return list[_selectedPollIndex];
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final currentPoll = _currentPoll;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar & Navigation Header
            _buildTopAppBar(context),

            // Poll Status Filter Chips (All, Active, Closed, Empty Toggle)
            _buildFilterRow(),

            // Main Body Content
            Expanded(
              child: currentPoll == null
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Poll Navigation Cards Carousel / Selector
                          _buildPollSelectorCards(),

                          const SizedBox(height: 16),

                          // Section A: Poll Overview Card
                          _buildPollOverviewCard(currentPoll),

                          const SizedBox(height: 20),

                          // Section B: Poll Results Card with Visual Progress Bars
                          _buildPollResultsCard(currentPoll),

                          const SizedBox(height: 20),

                          // Section C: Response Summary Card
                          _buildResponseSummaryCard(currentPoll),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Top App Bar with back button & artist title badge
  Widget _buildTopAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back,
                color: AppColors.primaryText, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Column(
            children: const [
              Text(
                'Poll Results & Analytics',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Artist Dashboard • Fan Insights',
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
    );
  }

  /// Filter Chips for Status (All, Active, Closed)
  Widget _buildFilterRow() {
    final filters = ['All', 'Active', 'Closed'];

    return Container(
      height: 42,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          ...filters.map((filter) {
            final isSelected = _selectedFilter == filter && !_forceEmptyState;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: Text(filter),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedFilter = filter;
                      _forceEmptyState = false;
                      _selectedPollIndex = 0;
                    });
                  }
                },
                selectedColor: AppColors.primaryPurple,
                backgroundColor: AppColors.cardBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.primaryPurple
                        : AppColors.cardBorder,
                  ),
                ),
                labelStyle: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : AppColors.secondaryText,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            );
          }),
          // Optional Demo Toggle for Empty State
          Padding(
            padding: const EdgeInsets.only(left: 4.0),
            child: ActionChip(
              avatar: Icon(
                _forceEmptyState ? Icons.refresh : Icons.inbox_outlined,
                size: 14,
                color: _forceEmptyState
                    ? AppColors.primaryPink
                    : AppColors.secondaryText,
              ),
              label: Text(_forceEmptyState ? 'Reset' : 'Empty State Test'),
              backgroundColor: AppColors.cardBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              labelStyle: TextStyle(
                color: _forceEmptyState
                    ? AppColors.primaryPink
                    : AppColors.secondaryText,
                fontSize: 12,
              ),
              onPressed: () {
                setState(() {
                  _forceEmptyState = !_forceEmptyState;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Poll Selector Cards for navigating between polls
  Widget _buildPollSelectorCards() {
    final polls = _filteredPolls;
    if (polls.length <= 1) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Poll to Inspect',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 64,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: polls.length,
            itemBuilder: (context, index) {
              final poll = polls[index];
              final isSelected = index == _selectedPollIndex;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedPollIndex = index;
                  });
                },
                child: Container(
                  width: 220,
                  margin: const EdgeInsets.only(right: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryPurple.withValues(alpha: 0.25)
                        : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryPurple
                          : AppColors.cardBorder,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: poll.isActive
                              ? AppColors.success.withValues(alpha: 0.2)
                              : AppColors.primaryPink.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          poll.isActive ? Icons.poll : Icons.pie_chart,
                          color: poll.isActive
                              ? AppColors.success
                              : AppColors.primaryPink,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              poll.title,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.primaryText,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${poll.totalVotes} votes • ${poll.isActive ? 'Active' : 'Closed'}',
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Section A: Poll Overview Component
  Widget _buildPollOverviewCard(PollModel poll) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Bar: Category badge & Active/Closed Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryPurple.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppColors.primaryPurple.withValues(alpha: 0.5)),
                ),
                child: Text(
                  poll.category.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.accentCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: poll.isActive
                      ? AppColors.success.withValues(alpha: 0.18)
                      : AppColors.mutedText.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: poll.isActive
                        ? AppColors.success
                        : AppColors.secondaryText,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      poll.isActive
                          ? Icons.check_circle_outline
                          : Icons.lock_clock,
                      size: 13,
                      color: poll.isActive
                          ? AppColors.success
                          : AppColors.secondaryText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      poll.isActive ? 'Active Poll' : 'Closed Poll',
                      style: TextStyle(
                        color: poll.isActive
                            ? AppColors.success
                            : AppColors.secondaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Poll Title & Question
          Text(
            poll.title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            poll.question,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 14),

          // Metrics Summary Row (Created date, Total votes, Options, Closing info)
          Row(
            children: [
              _buildOverviewMetric(
                icon: Icons.calendar_today_outlined,
                label: 'Created',
                value: _formatDate(poll.createdAt),
              ),
              const SizedBox(width: 12),
              _buildOverviewMetric(
                icon: Icons.how_to_vote_outlined,
                label: 'Total Votes',
                value: poll.totalVotes.toString(),
                valueColor: AppColors.accentCyan,
              ),
              const SizedBox(width: 12),
              _buildOverviewMetric(
                icon: Icons.format_list_bulleted,
                label: 'Options',
                value: '${poll.options.length} Choices',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Duration & Closing Info Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined,
                    color: AppColors.primaryPink, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    poll.durationText,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

  Widget _buildOverviewMetric({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.secondaryText),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Section B: Poll Results Visual Progress Indicators Card
  Widget _buildPollResultsCard(PollModel poll) {
    return Container(
      padding: const EdgeInsets.all(18),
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
              Row(
                children: const [
                  Icon(Icons.bar_chart_rounded,
                      color: AppColors.primaryPurple, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'Poll Voting Breakdown',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                '${poll.totalVotes} Total Votes',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Display options list with progress bars
          ...poll.options.map((option) => _buildOptionResultTile(option)),
        ],
      ),
    );
  }

  /// Individual Option Tile with Vote Count, Percentage & Progress Bar
  Widget _buildOptionResultTile(PollOptionModel option) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: option.isWinner
            ? AppColors.primaryPurple.withValues(alpha: 0.12)
            : AppColors.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: option.isWinner
              ? AppColors.primaryPurple
              : AppColors.cardBorder,
          width: option.isWinner ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Option Header Row: Text + Winner Badge + % + Votes
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (option.isWinner) ...[
                      const Icon(Icons.stars_rounded,
                          color: AppColors.accentCoral, size: 18),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        option.text,
                        style: TextStyle(
                          color: option.isWinner
                              ? Colors.white
                              : AppColors.primaryText,
                          fontSize: 14,
                          fontWeight: option.isWinner
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${option.percentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: option.isWinner
                          ? AppColors.accentCyan
                          : AppColors.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${option.votes} votes',
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Horizontal Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                  height: 10,
                  width: double.infinity,
                  color: AppColors.cardBorder,
                ),
                FractionallySizedBox(
                  widthFactor: (option.percentage / 100).clamp(0.0, 1.0),
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: option.isWinner
                          ? AppColors.primaryGradient
                          : const LinearGradient(
                              colors: [
                                AppColors.accentCyan,
                                AppColors.primaryPurple,
                              ],
                            ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (option.isWinner) ...[
            const SizedBox(height: 8),
            Row(
              children: const [
                Icon(Icons.emoji_events,
                    color: AppColors.warning, size: 14),
                SizedBox(width: 4),
                Text(
                  'Most Popular Option',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Section C: Response Summary Card
  Widget _buildResponseSummaryCard(PollModel poll) {
    final winningOption = poll.winningOption;

    return Container(
      padding: const EdgeInsets.all(18),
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
            children: const [
              Text(
                'Response Summary',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.analytics_outlined,
                  color: AppColors.accentCyan, size: 20),
            ],
          ),
          const SizedBox(height: 14),

          // Key Stats Row (Total Responses, Winning Choice %, Participants)
          Row(
            children: [
              Expanded(
                child: _buildSummaryStatTile(
                  label: 'Total Responses',
                  value: poll.totalVotes.toString(),
                  icon: Icons.how_to_vote,
                  color: AppColors.primaryPurple,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryStatTile(
                  label: 'Top Option Lead',
                  value: winningOption != null
                      ? '${winningOption.percentage.toStringAsFixed(1)}%'
                      : 'N/A',
                  icon: Icons.pie_chart,
                  color: AppColors.primaryPink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryStatTile(
                  label: 'Participants',
                  value: poll.totalParticipants.toString(),
                  icon: Icons.people_outline,
                  color: AppColors.accentCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Most Popular Choice Feature
          if (winningOption != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primaryPurple.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.cardBackground,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emoji_events_rounded,
                        color: AppColors.warning, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Most Popular Choice',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          winningOption.text,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${winningOption.votes} Votes',
                    style: const TextStyle(
                      color: AppColors.accentCyan,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Short Narrative Summary
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBorder.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline,
                    color: AppColors.warning, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    poll.summaryText,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action Button to View Full Detailed Summary Screen
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.pollResponseSummary,
                  arguments: poll,
                );
              },
              icon: const Icon(Icons.insights_rounded,
                  color: Colors.white, size: 18),
              label: const Text(
                'View Detailed Response Summary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStatTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Section E: Empty State Component
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder, width: 2),
              ),
              child: const Icon(
                Icons.poll_outlined,
                size: 64,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Poll Results Available',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'There are currently no fan polls matching your selected filter. Create a new poll or check back after fans submit their votes.',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _selectedFilter = 'All';
                  _forceEmptyState = false;
                  _selectedPollIndex = 0;
                });
              },
              icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
              label: const Text(
                'Reset Filters',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
