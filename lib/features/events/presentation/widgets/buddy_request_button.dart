import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';

class BuddyRequestButton extends StatelessWidget {
  final bool isRequestSent;
  final VoidCallback onPressed;

  const BuddyRequestButton({
    super.key,
    required this.isRequestSent,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        gradient: isRequestSent ? null : AppColors.primaryGradient,
        color: isRequestSent ? AppColors.searchBackground : null,
        borderRadius: BorderRadius.circular(16),
        border: isRequestSent ? Border.all(color: AppColors.cardBorder) : null,
        boxShadow: isRequestSent
            ? null
            : [
                BoxShadow(
                  color: AppColors.primaryPurple.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isRequestSent ? Icons.check_circle_outline : Icons.person_add_outlined,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isRequestSent ? 'Request Sent' : 'Send buddy request',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
