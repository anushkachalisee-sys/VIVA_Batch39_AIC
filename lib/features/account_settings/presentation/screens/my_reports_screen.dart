import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/gradient_button.dart';

import '../widgets/account_settings_backdrop.dart';
import 'report_model.dart';

/// US22 Screen 3: My Reports / Report Status Screen.
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  @override
  Widget build(BuildContext context) {
    final reports = ReportRepository.reports;

    return AccountSettingsScaffold(
      title: 'My Reports',
      subtitle: 'Track the status of your submitted reports',
      body: reports.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.space24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardBackground,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Icon(
                        Icons.report_gmailerrorred_rounded,
                        size: 40,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.space16),
                    Text(
                      'No Reports Yet',
                      style: AppTextStyles.heading3.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: AppDimensions.space8),
                    Text(
                      "You haven't submitted any reports yet.",
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppDimensions.space24),
                    GradientButton(
                      text: 'Report Content',
                      width: 200,
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.reportContent);
                      },
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(AppDimensions.space16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppDimensions.space16),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.reportDetails,
                        arguments: report,
                      );
                    },
                    borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.space16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                report.id,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: report.statusColor.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
                                  border: Border.all(
                                    color: report.statusColor.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  report.status,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: report.statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryPurple.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
                                ),
                                child: Text(
                                  report.contentType,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.primaryPurple,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppDimensions.space8),
                              Expanded(
                                child: Text(
                                  'By ${report.contentOwnerName}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.secondaryText,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Reason: ${report.reason}',
                            style: AppTextStyles.body.copyWith(
                              fontSize: 13.5,
                              color: AppColors.primaryText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '"${report.contentPreview}"',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.mutedText,
                              fontStyle: FontStyle.italic,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
