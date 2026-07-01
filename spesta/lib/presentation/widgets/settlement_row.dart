import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/debt_simplifier.dart';

/// Satu baris settlement: [From] → [To] · Rp amount
class SettlementRow extends StatelessWidget {
  final Settlement settlement;

  const SettlementRow({super.key, required this.settlement});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // From chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.surface3,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              settlement.from.name,
              style: AppTextStyles.bodySmallBold,
            ),
          ),
          const SizedBox(width: 8),
          // Arrow
          const Icon(Icons.arrow_forward, size: 14, color: AppColors.green),
          const SizedBox(width: 8),
          // To chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.surface3,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              settlement.to.name,
              style: AppTextStyles.bodySmallBold,
            ),
          ),
          const Spacer(),
          // Amount
          Text(
            'Rp${settlement.amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
            style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.green),
          ),
        ],
      ),
    );
  }
}
