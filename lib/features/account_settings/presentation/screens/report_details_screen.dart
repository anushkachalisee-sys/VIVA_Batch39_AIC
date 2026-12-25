import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

import '../widgets/account_settings_backdrop.dart';
import 'report_model.dart';

/// US22 Screen 4: Report Details Screen.
class ReportDetailsScreen extends StatelessWidget {
  final ReportItem report;

  const ReportDetailsScreen({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    return AccountSettingsScaffold(
      title: 'Report Details',
      subtitle: report.id,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppDimensions.space8),

            // Status Banner Card
            Container(
              padding: const EdgeInsets.all(AppDimensions.space16),
              decoration: BoxDecoration(
                color: report.statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                border: Border.all(
                  color: report.statusColor.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: report.statusColor.withValues(alpha: 0.25),
                    ),
                    child: Icon(
                      report.status == 'Resolved'
                          ? Icons.check_circle_rounded
                          : report.status == 'Rejected'
                              ? Icons.cancel_rounded
                              : Icons.hourglass_top_rounded,
                      color: report.statusColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status: ${report.status}',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                            color: report.statusColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          report.statusExplanation,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryText,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space24),
            Text(
              'Report Information',
              style: AppTextStyles.sectionTitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.space12),

            // Details Card
            Container(
              padding: const EdgeInsets.all(AppDimensions.space16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(
                    label: 'Report ID',
                    value: report.id,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    label: 'Content Type',
                    value: report.contentType,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    label: 'Content Owner',
                    value: report.contentOwnerName,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    label: 'Report Reason',
                    value: report.reason,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    label: 'Submission Date',
                    value: '${report.submissionDate.toLocal().toIso8601String().split('T').first} at ${report.submissionDate.hour.toString().padLeft(2, '0')}:${report.submissionDate.minute.toString().padLeft(2, '0')}',
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space24),
            Text(
              'Reported Content Preview',
              style: AppTextStyles.sectionTitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.space12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.space16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                '"${report.contentPreview}"',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.secondaryText,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            if (report.additionalDetails.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.space24),
              Text(
                'Additional Details Provided',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.space12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.space16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  report.additionalDetails,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.space32),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.mutedText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.body.copyWith(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
