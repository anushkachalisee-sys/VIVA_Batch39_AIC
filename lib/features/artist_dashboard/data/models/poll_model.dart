/// Individual poll option model representing a single choice in a poll.
class PollOptionModel {
  final String id;
  final String text;
  final int votes;
  final double percentage;
  final bool isWinner;

  PollOptionModel({
    required this.id,
    required this.text,
    required this.votes,
    this.percentage = 0.0,
    this.isWinner = false,
  });

  PollOptionModel copyWith({
    String? id,
    String? text,
    int? votes,
    double? percentage,
    bool? isWinner,
  }) {
    return PollOptionModel(
      id: id ?? this.id,
      text: text ?? this.text,
      votes: votes ?? this.votes,
      percentage: percentage ?? this.percentage,
      isWinner: isWinner ?? this.isWinner,
    );
  }
}

/// Data model representing an Artist Poll and its complete response metrics (US48).
class PollModel {
  final String id;
  final String title;
  final String question;
  final String category;
  final DateTime createdAt;
  final DateTime closingDate;
  final bool isActive;
  final String durationText;
  final List<PollOptionModel> options;
  final int totalVotes;
  final int totalParticipants;
  final String summaryText;

  PollModel({
    required this.id,
    required this.title,
    required this.question,
    required this.category,
    required this.createdAt,
    required this.closingDate,
    required this.isActive,
    required this.durationText,
    required this.options,
    required this.totalVotes,
    required this.totalParticipants,
    required this.summaryText,
  });

  /// Returns the winning (most voted) option if available.
  PollOptionModel? get winningOption {
    if (options.isEmpty) return null;
    return options.reduce((curr, next) => curr.votes > next.votes ? curr : next);
  }

  /// Factory method that automatically calculates voting percentages and identifies the winning option.
  factory PollModel.withComputedStats({
    required String id,
    required String title,
    required String question,
    required String category,
    required DateTime createdAt,
    required DateTime closingDate,
    required bool isActive,
    required String durationText,
    required List<PollOptionModel> rawOptions,
    required int totalParticipants,
    required String summaryText,
  }) {
    final int computedTotalVotes =
        rawOptions.fold(0, (sum, opt) => sum + opt.votes);
    PollOptionModel? highestOpt;
    if (rawOptions.isNotEmpty) {
      highestOpt = rawOptions.reduce(
          (curr, next) => curr.votes > next.votes ? curr : next);
    }

    final computedOptions = rawOptions.map((opt) {
      final double pct = computedTotalVotes > 0
          ? (opt.votes / computedTotalVotes) * 100
          : 0.0;
      final bool isWinning = highestOpt != null &&
          opt.id == highestOpt.id &&
          opt.votes > 0;
      return opt.copyWith(percentage: pct, isWinner: isWinning);
    }).toList();

    return PollModel(
      id: id,
      title: title,
      question: question,
      category: category,
      createdAt: createdAt,
      closingDate: closingDate,
      isActive: isActive,
      durationText: durationText,
      options: computedOptions,
      totalVotes: computedTotalVotes,
      totalParticipants: totalParticipants,
      summaryText: summaryText,
    );
  }

  /// Pre-populated realistic sample polls for artist dashboard analytics.
  static List<PollModel> get samplePolls => [
        PollModel.withComputedStats(
          id: 'poll_1',
          title: 'Next Single Release Selection',
          question:
              'Which unreleased track should we drop as our next official single?',
          category: 'Single Release',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          closingDate: DateTime.now().add(const Duration(days: 2)),
          isActive: true,
          durationText: '7 Days Duration • Closes in 2 days',
          totalParticipants: 4280,
          summaryText:
              'Acoustic Version of "Eclipse" led with overwhelming fan engagement, taking 45.3% of total votes across 4,280 participants.',
          rawOptions: [
            PollOptionModel(
                id: 'opt_1', text: 'Eclipse (Acoustic Version)', votes: 1940),
            PollOptionModel(
                id: 'opt_2', text: 'Midnight City (Club Remix)', votes: 1120),
            PollOptionModel(
                id: 'opt_3', text: 'Neon Sunset (Original Demo)', votes: 840),
            PollOptionModel(
                id: 'opt_4', text: 'Starlight (Live Stream Edit)', votes: 380),
          ],
        ),
        PollModel.withComputedStats(
          id: 'poll_2',
          title: '2025 World Tour City Selection',
          question:
              'Where should VIVA host our exclusive fan meetup & rooftop acoustic session?',
          category: 'Tour & Events',
          createdAt: DateTime.now().subtract(const Duration(days: 14)),
          closingDate: DateTime.now().subtract(const Duration(days: 2)),
          isActive: false,
          durationText: '12 Days Duration • Closed on Oct 24, 2024',
          totalParticipants: 6850,
          summaryText:
              'London secured the top spot with 3,150 votes (46.0%), closely followed by Berlin and Tokyo.',
          rawOptions: [
            PollOptionModel(
                id: 'opt_2_1',
                text: 'London, UK (O2 Arena Rooftop)',
                votes: 3150),
            PollOptionModel(
                id: 'opt_2_2',
                text: 'Berlin, Germany (Tempelhof Deck)',
                votes: 2100),
            PollOptionModel(
                id: 'opt_2_3',
                text: 'Tokyo, Japan (Shibuya Skyline)',
                votes: 1250),
            PollOptionModel(
                id: 'opt_2_4',
                text: 'Toronto, Canada (Harbourfront)',
                votes: 350),
          ],
        ),
        PollModel.withComputedStats(
          id: 'poll_3',
          title: 'Official Album Art Theme',
          question:
              'Help us choose the visual art direction for our upcoming vinyl album cover!',
          category: 'Visual & Merch',
          createdAt: DateTime.now().subtract(const Duration(days: 20)),
          closingDate: DateTime.now().subtract(const Duration(days: 8)),
          isActive: false,
          durationText: '10 Days Duration • Closed on Oct 18, 2024',
          totalParticipants: 3410,
          summaryText:
              'Retro Cyberpunk Aesthetic won with 52.8% of the vote, making it the official art direction for the physical vinyl release.',
          rawOptions: [
            PollOptionModel(
                id: 'opt_3_1',
                text: 'Retro Cyberpunk Aesthetic',
                votes: 1800),
            PollOptionModel(
                id: 'opt_3_2', text: 'Minimalist Monochrome', votes: 950),
            PollOptionModel(
                id: 'opt_3_3', text: 'Surrealist Oil Painting', votes: 660),
          ],
        ),
        PollModel.withComputedStats(
          id: 'poll_4',
          title: 'Upcoming Merchandise Item',
          question: 'What merch design should we print for the Fall collection?',
          category: 'Merchandise',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          closingDate: DateTime.now().add(const Duration(days: 6)),
          isActive: true,
          durationText: '7 Days Duration • Closes in 6 days',
          totalParticipants: 1890,
          summaryText:
              'Embroidered Oversized Hoodie is currently leading with 49.2% of total fan votes.',
          rawOptions: [
            PollOptionModel(
                id: 'opt_4_1',
                text: 'Embroidered Oversized Hoodie',
                votes: 930),
            PollOptionModel(
                id: 'opt_4_2', text: 'Vintage Tour Acid Wash Tee', votes: 620),
            PollOptionModel(
                id: 'opt_4_3', text: 'Enamel Pin Set & Patch Kit', votes: 340),
          ],
        ),
      ];
}
