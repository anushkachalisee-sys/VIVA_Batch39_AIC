import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/core/widgets/custom_text_field.dart';
import 'package:viva/core/widgets/gradient_button.dart';

import '../widgets/account_settings_backdrop.dart';

/// US23 Screen C: Frontend-only Change Password screen with simulated submission.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String _newPasswordText = '';

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _newPasswordText.length >= 8;
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_newPasswordText);
  bool get _hasLetter => RegExp(r'[a-zA-Z]').hasMatch(_newPasswordText);

  String? _validateCurrentPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Current password is required';
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'New password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must include a number';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(value)) {
      return 'Password must include a letter';
    }
    if (value == _currentPasswordController.text &&
        _currentPasswordController.text.isNotEmpty) {
      return 'New password must be different from current password';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your new password';
    }
    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _handleUpdatePassword() async {
    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      await AppNotifications.showError(
        'Please fix the highlighted password errors.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    // Simulate local password update without modifying Firebase Auth.
    await Future<void>.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    await AppNotifications.showSuccess('Password updated successfully.');

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, AppRoutes.passwordUpdated);
  }

  @override
  Widget build(BuildContext context) {
    return AccountSettingsScaffold(
      title: 'Change Password',
      subtitle: 'Keep your account secure',
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.space16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimensions.space12),

              // 1. Current Password
              CustomTextField(
                controller: _currentPasswordController,
                hintText: 'Current Password',
                obscureText: _obscureCurrent,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.secondaryText,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  tooltip: _obscureCurrent ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscureCurrent
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.secondaryText,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureCurrent = !_obscureCurrent;
                    });
                  },
                ),
                validator: _validateCurrentPassword,
              ),

              const SizedBox(height: AppDimensions.space16),

              // 2. New Password
              CustomTextField(
                controller: _newPasswordController,
                hintText: 'New Password',
                obscureText: _obscureNew,
                textInputAction: TextInputAction.next,
                onChanged: (value) {
                  setState(() {
                    _newPasswordText = value;
                  });
                },
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.secondaryText,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  tooltip: _obscureNew ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscureNew
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.secondaryText,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureNew = !_obscureNew;
                    });
                  },
                ),
                validator: _validateNewPassword,
              ),

              const SizedBox(height: AppDimensions.space16),

              // 3. Confirm New Password
              CustomTextField(
                controller: _confirmPasswordController,
                hintText: 'Confirm New Password',
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (!_isSubmitting) {
                    _handleUpdatePassword();
                  }
                },
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.secondaryText,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.secondaryText,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirm = !_obscureConfirm;
                    });
                  },
                ),
                validator: _validateConfirmPassword,
              ),

              const SizedBox(height: AppDimensions.space24),

              // Real-time password requirement rows
              _PasswordRuleRow(
                label: 'At least 8 characters',
                isMet: _hasMinLength,
              ),
              const SizedBox(height: AppDimensions.space8),
              _PasswordRuleRow(
                label: 'Include a number',
                isMet: _hasNumber,
              ),
              const SizedBox(height: AppDimensions.space8),
              _PasswordRuleRow(
                label: 'Include a letter',
                isMet: _hasLetter,
              ),

              const SizedBox(height: AppDimensions.space32),

              GradientButton(
                text: 'Update Password',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _handleUpdatePassword,
              ),

              const SizedBox(height: AppDimensions.space16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordRuleRow extends StatelessWidget {
  final String label;
  final bool isMet;

  const _PasswordRuleRow({
    required this.label,
    required this.isMet,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.success;
    final inactiveColor = AppColors.secondaryText;

    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Icon(
            isMet
                ? Icons.check_circle_outline_rounded
                : Icons.radio_button_unchecked_rounded,
            key: ValueKey<bool>(isMet),
            size: 18,
            color: isMet ? activeColor : inactiveColor,
          ),
        ),
        const SizedBox(width: AppDimensions.space8),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: isMet ? AppColors.primaryText : AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
