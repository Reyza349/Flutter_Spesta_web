import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// Card statistik di baris atas dashboard.
/// Menampilkan label, nilai utama, dan detail perubahan.
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? changeText;
  final Color? valueColor;
  final Color? changeColor;
  final bool isAccent;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.changeText,
    this.valueColor,
    this.changeColor,
    this.isAccent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isAccent ? AppColors.greenBgAccent : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAccent ? AppColors.borderGreen : AppColors.border,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextStyles.label.copyWith(
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.statValue.copyWith(
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
          if (changeText != null) ...[
            const SizedBox(height: 4),
            Text(
              changeText!,
              style: AppTextStyles.meta.copyWith(
                color: changeColor ?? AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
