import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/expense.dart';
import '../../data/models/member.dart';

/// Satu baris transaksi di daftar transaksi.
class TransactionTile extends StatelessWidget {
  final Expense expense;
  final List<Member> members;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.expense,
    required this.members,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = _categoryInfo(expense.category);
    final payer = _findMemberName(expense.paidByMemberId);
    final splitNames = expense.splitAmounts.keys
        .map(_findMemberName)
        .join(', ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Ikon kategori
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: cat.bgColor,
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Icon(cat.icon, size: 15, color: cat.color),
          ),
          const SizedBox(width: 12),
          // Info transaksi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: AppTextStyles.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  '${CurrencyFormatter.formatDate(expense.date)} · Dibagi ke: ${expense.splitAmounts.length == members.length ? 'semua' : splitNames}',
                  style: AppTextStyles.meta,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Amount + payer
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(expense.amount),
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 1),
              Text(
                'dibayar $payer',
                style: AppTextStyles.meta.copyWith(color: AppColors.green),
              ),
            ],
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onDelete,
              borderRadius: BorderRadius.circular(4),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.close, size: 14, color: AppColors.textMuted),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _findMemberName(String memberId) {
    try {
      return members.firstWhere((m) => m.id == memberId).name;
    } catch (_) {
      return '?';
    }
  }

  _CategoryDisplayInfo _categoryInfo(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
        return _CategoryDisplayInfo(
          icon: Icons.restaurant,
          color: AppColors.catFood,
          bgColor: AppColors.catFoodBg,
        );
      case 'transportasi':
        return _CategoryDisplayInfo(
          icon: Icons.directions_car,
          color: AppColors.catTransport,
          bgColor: AppColors.catTransportBg,
        );
      case 'akomodasi':
        return _CategoryDisplayInfo(
          icon: Icons.hotel,
          color: AppColors.catHotel,
          bgColor: AppColors.catHotelBg,
        );
      case 'tiket':
        return _CategoryDisplayInfo(
          icon: Icons.confirmation_number,
          color: AppColors.catTicket,
          bgColor: AppColors.catTicketBg,
        );
      default:
        return _CategoryDisplayInfo(
          icon: Icons.receipt_long,
          color: AppColors.textSecondary,
          bgColor: AppColors.surface3,
        );
    }
  }
}

class _CategoryDisplayInfo {
  final IconData icon;
  final Color color;
  final Color bgColor;

  _CategoryDisplayInfo({
    required this.icon,
    required this.color,
    required this.bgColor,
  });
}
