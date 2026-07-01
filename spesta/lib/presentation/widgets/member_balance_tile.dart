import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/member.dart';

/// Satu baris saldo anggota di panel member balances.
class MemberBalanceTile extends StatelessWidget {
  final Member member;
  final double balance;
  final int colorIndex;

  const MemberBalanceTile({
    super.key,
    required this.member,
    required this.balance,
    this.colorIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = balance > 0.01;
    final isNegative = balance < -0.01;
    final statusText = isPositive
        ? 'Akan menerima'
        : isNegative
            ? 'Perlu bayar'
            : 'Lunas';
    final statusColor = isPositive
        ? AppColors.green
        : isNegative
            ? AppColors.red
            : AppColors.textSecondary;
    final balanceColor = statusColor;

    final idx = colorIndex % AppColors.avatarColors.length;
    final avatarColor = AppColors.avatarColors[idx];
    final avatarBg = AppColors.avatarBgColors[idx];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              member.initials,
              style: AppTextStyles.bodySmallBold.copyWith(color: avatarColor),
            ),
          ),
          const SizedBox(width: 10),
          // Name + status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name, style: AppTextStyles.bodySmallBold),
                const SizedBox(height: 1),
                Text(
                  statusText,
                  style: TextStyle(fontSize: 10, color: statusColor),
                ),
              ],
            ),
          ),
          // Balance amount
          Text(
            CurrencyFormatter.formatBalance(balance),
            style: AppTextStyles.cardTitle.copyWith(color: balanceColor),
          ),
        ],
      ),
    );
  }
}
