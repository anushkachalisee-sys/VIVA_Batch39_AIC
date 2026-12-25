import 'package:flutter/material.dart';

/// Model representing reportable content passed from various screens in VIVA.
class ReportableContent {
  final String contentType; // e.g. "Artist Post", "Community Post", "Comment", "Profile"
  final String ownerName;
  final String ownerAvatar;
  final String previewText;

  ReportableContent({
    required this.contentType,
    required this.ownerName,
    required this.ownerAvatar,
    required this.previewText,
  });

  static ReportableContent defaultContent() {
    return ReportableContent(
      contentType: 'Community Post',
      ownerName: 'Alex Rivers',
      ownerAvatar: '',
      previewText: 'Check out this sketchy link for free concert tickets and merchandise...',
    );
  }
}

/// Model representing a submitted content report.
class ReportItem {
  final String id;
  final String contentType;
  final String contentOwnerName;
  final String contentOwnerAvatar;
  final String contentPreview;
  final String reason;
  final String additionalDetails;
  final DateTime submissionDate;
  final String status; // "Pending", "Under Review", "Resolved", "Rejected"

  ReportItem({
    required this.id,
    required this.contentType,
    required this.contentOwnerName,
    required this.contentOwnerAvatar,
    required this.contentPreview,
    required this.reason,
    required this.additionalDetails,
    required this.submissionDate,
    required this.status,
  });

  String get statusExplanation {
    switch (status) {
      case 'Pending':
        return 'Your report has been received and is waiting for initial review by our moderation team.';
      case 'Under Review':
        return 'Our moderation team is actively investigating the reported content for community guideline violations.';
      case 'Resolved':
        return 'This content was found to violate VIVA community guidelines and has been removed or actioned.';
      case 'Rejected':
        return 'After careful review, this content was determined not to violate VIVA community guidelines.';
      default:
        return 'Your report is currently being processed.';
    }
  }

  Color get statusColor {
    switch (status) {
      case 'Pending':
        return const Color(0xFFF59E0B); // Amber / Warning
      case 'Under Review':
        return const Color(0xFF3B82F6); // Blue / Info
      case 'Resolved':
        return const Color(0xFF10B981); // Green / Success
      case 'Rejected':
        return const Color(0xFFEF4444); // Red / Error
      default:
        return Colors.grey;
    }
  }

  static ReportItem defaultSample() {
    return ReportItem(
      id: '#VIVA-REP-49281',
      contentType: 'Community Post',
      contentOwnerName: 'Alex Rivers',
      contentOwnerAvatar: '',
      contentPreview: 'Check out this sketchy link for free concert tickets...',
      reason: 'Spam or Misleading Content',
      additionalDetails: 'User is posting phishing links pretending to give free festival passes.',
      submissionDate: DateTime.now().subtract(const Duration(hours: 4)),
      status: 'Under Review',
    );
  }
}

/// In-memory repository store for frontend mock reports demonstration.
class ReportRepository {
  static final List<ReportItem> reports = [
    ReportItem(
      id: '#VIVA-REP-49281',
      contentType: 'Community Post',
      contentOwnerName: 'Alex Rivers',
      contentOwnerAvatar: '',
      contentPreview: 'Check out this sketchy link for free concert tickets...',
      reason: 'Spam or Misleading Content',
      additionalDetails: 'User is posting phishing links pretending to give free festival passes.',
      submissionDate: DateTime.now().subtract(const Duration(hours: 4)),
      status: 'Under Review',
    ),
    ReportItem(
      id: '#VIVA-REP-38192',
      contentType: 'Comment',
      contentOwnerName: 'SoundWave_99',
      contentOwnerAvatar: '',
      contentPreview: 'You have no idea what good music is, absolute trash...',
      reason: 'Harassment or Bullying',
      additionalDetails: 'Targeting other users with toxic language in discussion comments.',
      submissionDate: DateTime.now().subtract(const Duration(days: 2)),
      status: 'Resolved',
    ),
  ];

  static void addReport(ReportItem report) {
    reports.insert(0, report);
  }
}
