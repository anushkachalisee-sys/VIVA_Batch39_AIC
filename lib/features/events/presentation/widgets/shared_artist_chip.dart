import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';

class SharedArtistChip extends StatelessWidget {
  final String artistName;

  const SharedArtistChip({
    super.key,
    required this.artistName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.searchBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '♫ ',
            style: TextStyle(color: AppColors.accentCyan, fontSize: 13),
          ),
          Text(
            artistName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
