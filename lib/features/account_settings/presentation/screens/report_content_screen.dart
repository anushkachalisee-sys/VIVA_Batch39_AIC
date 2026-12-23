import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/custom_text_field.dart';
import 'package:viva/core/widgets/gradient_button.dart';

import '../widgets/account_settings_backdrop.dart';
import 'report_model.dart';

/// US22 Screen 1: Report Content Form Screen.
/// Allows users to report inappropriate content with selectable reasons and optional details.
class ReportContentScreen extends StatefulWidget {
  final ReportableContent content;

  const ReportContentScreen({
    super.key,
    required this.content,
  });

  @override
  State<ReportContentScreen> createState() => _ReportContentScreenState();
}

class _ReportContentScreenState extends State<ReportContentScreen> {
  final List<String> _reasons = [
    'Spam or Misleading Content',
    'Harassment or Bullying',
    'Hate Speech',
    'Inappropriate or Offensive Content',
    'Copyright Violation',
    'Fake Account or Impersonation',
    'Other',
  ];

  String? _selectedReason;
  final TextEditingController _detailsController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  void _submitReport() {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a report reason before submitting.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    // Simulate submission delay
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      final randomId = '#VIVA-REP-${10000 + (DateTime.now().millisecondsSinceEpoch % 90000)}';
      final newReport = ReportItem(
        id: randomId,
        contentType: widget.content.contentType,
        contentOwnerName: widget.content.ownerName,
        contentOwnerAvatar: widget.content.ownerAvatar,
        contentPreview: widget.content.previewText,
        reason: _selectedReason!,
        additionalDetails: _detailsController.text.trim(),
        submissionDate: DateTime.now(),
        status: 'Pending',
      );

      ReportRepository.addReport(newReport);

      setState(() {
        _isSubmitting = false;
      });

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.reportSuccess,
        arguments: randomId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AccountSettingsScaffold(
      title: 'Report Content',
      subtitle: 'Help us keep VIVA safe and respectful.',
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppDimensions.space8),
            Text(
              'Content Being Reported',
              style: AppTextStyles.sectionTitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.space12),

            // Content Preview Card
            Container(
              padding: const EdgeInsets.all(AppDimensions.space16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.avatarGradient,
                    ),
                    child: Center(
                      child: Text(
                        widget.content.ownerName.isNotEmpty
                            ? widget.content.ownerName[0].toUpperCase()
                            : 'V',
                        style: AppTextStyles.button.copyWith(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.content.ownerName,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
                                border: Border.all(
                                  color: AppColors.primaryPurple.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                widget.content.contentType,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.primaryPurple,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '"${widget.content.previewText}"',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.secondaryText,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space24),
            Text(
              'Select Report Reason',
              style: AppTextStyles.sectionTitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Why are you reporting this content?',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: AppDimensions.space12),

            // Selectable Reasons List
            ..._reasons.map((reason) {
              final isSelected = _selectedReason == reason;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.space8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedReason = reason;
                    });
                  },
                  borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.space16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryPurple.withValues(alpha: 0.15)
                          : AppColors.searchBackground,
                      borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryPurple
                            : AppColors.searchBorder,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: isSelected
                              ? AppColors.primaryPurple
                              : AppColors.mutedText,
                          size: 20,
                        ),
                        const SizedBox(width: AppDimensions.space12),
                        Expanded(
                          child: Text(
                            reason,
                            style: AppTextStyles.body.copyWith(
                              color: isSelected
                                  ? AppColors.primaryText
                                  : AppColors.secondaryText,
                              fontWeight:
                                  isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: AppDimensions.space24),
            Text(
              'Additional Details (Optional)',
              style: AppTextStyles.sectionTitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.space12),
            CustomTextField(
              controller: _detailsController,
              hintText: 'Please provide more details about this report...',
              maxLines: 4,
              maxLength: 500,
              height: 120,
            ),

            const SizedBox(height: AppDimensions.space32),
            GradientButton(
              text: 'Submit Report',
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submitReport,
            ),
            const SizedBox(height: AppDimensions.space32),
          ],
        ),
      ),
    );
  }
}
