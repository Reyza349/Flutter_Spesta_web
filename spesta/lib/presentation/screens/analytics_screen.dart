import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/group.dart';
import '../../data/models/expense.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/expense_provider.dart';
import '../widgets/sidebar_widget.dart';
import '../widgets/donut_chart_widget.dart';

class AnalyticsScreen extends ConsumerWidget {
  final String groupId;

  const AnalyticsScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupListProvider);
    final group = groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => Group(name: 'Grup Tidak Ditemukan'),
    );

    if (group.name == 'Grup Tidak Ditemukan') {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text('Grup tidak ditemukan', style: AppTextStyles.titleMedium),
        ),
      );
    }

    final expenses = ref.watch(expenseListProvider(groupId));
    final expenseNotifier = ref.watch(expenseListProvider(groupId).notifier);
    final categoryBreakdown = expenseNotifier.categoryBreakdown;
    final totalAmount = expenseNotifier.totalAmount;

    // Leaderboard of spenders: memberId -> sum of amount they paid
    final Map<String, double> memberPaidSums = {
      for (final m in group.members) m.id: 0.0,
    };
    for (final exp in expenses) {
      memberPaidSums[exp.paidByMemberId] =
          (memberPaidSums[exp.paidByMemberId] ?? 0.0) + exp.amount;
    }

    // Sort members by total amount paid
    final sortedMembers = group.members.toList()
      ..sort((a, b) {
        final paidA = memberPaidSums[a.id] ?? 0.0;
        final paidB = memberPaidSums[b.id] ?? 0.0;
        return paidB.compareTo(paidA);
      });

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 1024;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: isDesktop
              ? Row(
                  children: [
                    const SidebarWidget(),
                    Container(width: 0.5, color: AppColors.border),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTopNav(group),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: _buildMainContent(
                                group,
                                categoryBreakdown,
                                totalAmount,
                                sortedMembers,
                                memberPaidSums,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _buildTopNav(group, showMenuButton: true),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildMainContent(
                          group,
                          categoryBreakdown,
                          totalAmount,
                          sortedMembers,
                          memberPaidSums,
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildTopNav(Group group, {bool showMenuButton = false}) {
    return Builder(
      builder: (context) {
        return Container(
          height: 52,
          color: AppColors.topBar,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              if (showMenuButton) ...[
                IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.textSecondary),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                ),
                const SizedBox(width: 8),
              ],
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Text('💚', style: TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 8),
              Text(
                'Spesta',
                style: AppTextStyles.titleMedium.copyWith(letterSpacing: 0.5),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenMuted,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderGreen, width: 0.5),
                ),
                child: Text(
                  '${group.emoji} ${group.name}',
                  style: AppTextStyles.label.copyWith(color: AppColors.green),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.notifications_none_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A3A2A), Color(0xFF00C853)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderGreen, width: 1.5),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'RZ',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainContent(
    Group group,
    Map<String, double> categoryBreakdown,
    double totalAmount,
    List<dynamic> sortedMembers,
    Map<String, double> memberPaidSums,
  ) {
    final double averagePerPerson = group.members.isNotEmpty
        ? totalAmount / group.members.length
        : 0.0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Header
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Analitik Pengeluaran', style: AppTextStyles.displayLarge),
              SizedBox(height: 2),
              Text(
                'Analisis pengeluaran berdasarkan kategori dan kontribusi anggota.',
                style: AppTextStyles.meta,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Total and Average Summary
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL PENGELUARAN',
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.format(totalAmount),
                        style: AppTextStyles.displayLarge.copyWith(
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RATA-RATA / ANGGOTA',
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.format(averagePerPerson),
                        style: AppTextStyles.displayLarge.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Categories & Leaderboard Grid
          LayoutBuilder(
            builder: (context, gridConstraints) {
              final isWide = gridConstraints.maxWidth > 700;
              final childWidget1 = _buildCategoryAnalysis(
                categoryBreakdown,
                totalAmount,
              );
              final childWidget2 = _buildLeaderboard(
                sortedMembers,
                memberPaidSums,
                totalAmount,
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: childWidget1),
                    const SizedBox(width: 16),
                    Expanded(child: childWidget2),
                  ],
                );
              } else {
                return Column(
                  children: [
                    childWidget1,
                    const SizedBox(height: 16),
                    childWidget2,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryAnalysis(Map<String, double> breakdown, double total) {
    final sorted = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'ANALISIS KATEGORI',
              style: AppTextStyles.label.copyWith(letterSpacing: 0.8),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Donut chart wrap
          if (total == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('Belum ada data', style: AppTextStyles.meta),
              ),
            )
          else ...[
            DonutChartWidget(breakdown: breakdown),
            const Divider(height: 1, color: AppColors.border),

            // Linear Progress Bar breakdown list
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: sorted.map((entry) {
                  final pct = entry.value / total;
                  final Color catColor = _categoryColor(entry.key);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.key, style: AppTextStyles.bodyMedium),
                            Text(
                              '${CurrencyFormatter.format(entry.value)} (${(pct * 100).round()}%)',
                              style: AppTextStyles.bodySmallBold.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 6,
                            backgroundColor: AppColors.surface3,
                            valueColor: AlwaysStoppedAnimation<Color>(catColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLeaderboard(
    List<dynamic> sortedMembers,
    Map<String, double> paidSums,
    double total,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'KONTRIBUSI PEMBAYARAN',
              style: AppTextStyles.label.copyWith(letterSpacing: 0.8),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          if (sortedMembers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('Belum ada anggota', style: AppTextStyles.meta),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedMembers.length,
              itemBuilder: (context, index) {
                final member = sortedMembers[index];
                final double paid = paidSums[member.id] ?? 0.0;
                final double pct = total > 0 ? paid / total : 0.0;
                final idx = index % AppColors.avatarColors.length;
                final avatarColor = AppColors.avatarColors[idx];
                final avatarBg = AppColors.avatarBgColors[idx];

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.border, width: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Rank number
                      Text(
                        '#${index + 1}',
                        style: AppTextStyles.bodySmallBold.copyWith(
                          color: index == 0
                              ? AppColors.green
                              : AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Avatar initials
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
                          style: AppTextStyles.bodySmallBold.copyWith(
                            color: avatarColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Member name + percentage progress bar
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 4,
                                backgroundColor: AppColors.surface3,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  index == 0
                                      ? AppColors.green
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Total paid amount
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.format(paid),
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: paid > 0
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${(pct * 100).round()}% dari total',
                            style: AppTextStyles.meta,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
        return AppColors.catFood;
      case 'transportasi':
        return AppColors.catTransport;
      case 'akomodasi':
        return AppColors.catHotel;
      case 'tiket':
        return AppColors.catTicket;
      default:
        return AppColors.textSecondary;
    }
  }
}
