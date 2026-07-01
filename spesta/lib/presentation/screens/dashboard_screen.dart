import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/expense.dart';
import '../../data/models/group.dart';
import '../../data/models/member.dart';
import '../../domain/providers/expense_derived_provider.dart';
import '../../domain/providers/expense_provider.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/settlement_provider.dart';
import '../../core/utils/debt_simplifier.dart';
import '../widgets/coin_canvas_widget.dart';
import '../widgets/donut_chart_widget.dart';
import '../widgets/member_balance_tile.dart';
import '../widgets/sidebar_widget.dart';
import '../widgets/stat_card.dart';
import '../widgets/settlement_row.dart';
import '../widgets/transaction_tile.dart';

import 'export_screen.dart';
import 'member_screen.dart';
import 'transaction_screen.dart';

class DashboardScreen extends ConsumerWidget {
  final String groupId;

  const DashboardScreen({super.key, required this.groupId});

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
    final settlements = ref.watch(settlementProvider(groupId));
    final netBalance = ref.watch(netBalanceProvider(groupId));

    final categoryBreakdown = ref.watch(
      expenseCategoryBreakdownProvider(groupId),
    );
    final totalAmount = ref.watch(expenseTotalProvider(groupId));

    final myMemberId = group.members.isNotEmpty ? group.members.first.id : '';
    final myBalance = netBalance[myMemberId] ?? 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 1024;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: isDesktop
              ? _buildDesktopLayout(
                  context: context,
                  ref: ref,
                  group: group,
                  expenses: expenses,
                  settlements: settlements,
                  netBalance: netBalance,
                  categoryBreakdown: categoryBreakdown,
                  totalAmount: totalAmount,
                  myBalance: myBalance,
                )
              : _buildMobileLayout(
                  context: context,
                  ref: ref,
                  group: group,
                  expenses: expenses,
                  settlements: settlements,
                  netBalance: netBalance,
                  categoryBreakdown: categoryBreakdown,
                  totalAmount: totalAmount,
                  myBalance: myBalance,
                ),
        );
      },
    );
  }

  Widget _buildDesktopLayout({
    required BuildContext context,
    required WidgetRef ref,
    required Group group,
    required List<Expense> expenses,
    required List<Settlement> settlements,
    required Map<String, double> netBalance,
    required Map<String, double> categoryBreakdown,
    required double totalAmount,
    required double myBalance,
  }) {
    return Row(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PageHeader(
                        group: group,
                        expensesCount: expenses.length,
                        onAddExpense: () =>
                            _showAddExpenseDialog(context, group.id),
                      ),
                      const SizedBox(height: 16),
                      _StatsRow(
                        total: totalAmount,
                        myBalance: myBalance,
                        expensesCount: expenses.length,
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SizedBox(
                                // Hindari overflow/infinite height pada area
                                // 'Transaksi Terbaru' (Dashboard)
                                height: 400,
                                child: TransactionListCard(
                                  expenses: expenses,
                                  members: group.members,
                                  settlements: settlements,
                                  activeGroupId: group.id,
                                  onShowAll: () {
                                    ref
                                        .read(activeSidebarProvider.notifier)
                                        .state = SidebarPage
                                        .transaksi;
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 300,
                              child: ScrollConfiguration(
                                behavior: ScrollConfiguration.of(
                                  context,
                                ).copyWith(scrollbars: false),
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CoinCanvasWidget(),
                                      const SizedBox(height: 14),
                                      _buildRightPanelCard(
                                        title: 'ANALISIS KATEGORI',
                                        child: DonutChartWidget(
                                          breakdown: categoryBreakdown,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      MemberBalanceCard(
                                        members: group.members,
                                        netBalance: netBalance,
                                        onManageMembers: () {
                                          ref
                                              .read(
                                                activeSidebarProvider.notifier,
                                              )
                                              .state = SidebarPage
                                              .anggota;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout({
    required BuildContext context,
    required WidgetRef ref,
    required Group group,
    required List<Expense> expenses,
    required List<Settlement> settlements,
    required Map<String, double> netBalance,
    required Map<String, double> categoryBreakdown,
    required double totalAmount,
    required double myBalance,
  }) {
    return Column(
      children: [
        _buildTopNav(group, showMenuButton: true),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _PageHeader(
                  group: group,
                  expensesCount: expenses.length,
                  onAddExpense: () => _showAddExpenseDialog(context, group.id),
                ),
                const SizedBox(height: 16),
                _StatsRow(
                  total: totalAmount,
                  myBalance: myBalance,
                  expensesCount: expenses.length,
                ),
                const SizedBox(height: 16),
                const CoinCanvasWidget(),
                const SizedBox(height: 16),
                _buildRightPanelCard(
                  title: 'ANALISIS KATEGORI',
                  child: DonutChartWidget(breakdown: categoryBreakdown),
                ),
                const SizedBox(height: 16),
                TransactionListCard(
                  expenses: expenses,
                  members: group.members,
                  settlements: settlements,
                  activeGroupId: group.id,
                  onShowAll: () {
                    ref.read(activeSidebarProvider.notifier).state =
                        SidebarPage.transaksi;
                  },
                ),
                const SizedBox(height: 16),
                MemberBalanceCard(
                  members: group.members,
                  netBalance: netBalance,
                  onManageMembers: () {
                    ref.read(activeSidebarProvider.notifier).state =
                        SidebarPage.anggota;
                  },
                ),
              ],
            ),
          ),
        ),
      ],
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

  Widget _buildRightPanelCard({required String title, required Widget child}) {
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              title,
              style: AppTextStyles.label.copyWith(letterSpacing: 0.8),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          child,
        ],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, String groupId) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: TransactionScreen(groupId: groupId),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final Group group;
  final int expensesCount;
  final VoidCallback onAddExpense;

  const _PageHeader({
    required this.group,
    required this.expensesCount,
    required this.onAddExpense,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dashboard', style: AppTextStyles.displayLarge),
            const SizedBox(height: 2),
            Text(
              'Grup: ${group.name} · ${group.members.length} anggota · $expensesCount transaksi',
              style: AppTextStyles.meta,
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: onAddExpense,
          icon: const Icon(Icons.add, size: 14, color: Color(0xFF0A0A0A)),
          label: const Text('Tambah Transaksi'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: const Color(0xFF0A0A0A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: AppTextStyles.bodySmallBold.copyWith(fontSize: 12),
            elevation: 0,
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final double total;
  final double myBalance;
  final int expensesCount;

  const _StatsRow({
    required this.total,
    required this.myBalance,
    required this.expensesCount,
  });

  @override
  Widget build(BuildContext context) {
    final double receive = myBalance > 0.01 ? myBalance : 0.0;
    final double pay = myBalance < -0.01 ? -myBalance : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = (constraints.maxWidth - 24) / 3;
        final cardWidth = width < 120 ? 120.0 : width;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: StatCard(
                label: 'Total Pengeluaran',
                value: CurrencyFormatter.formatShort(total),
                changeText: 'dari $expensesCount transaksi',
                isAccent: true,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: StatCard(
                label: 'Kamu harus terima',
                value: receive > 0
                    ? '+${CurrencyFormatter.formatShort(receive)}'
                    : 'Rp0',
                valueColor: receive > 0
                    ? AppColors.green
                    : AppColors.textSecondary,
                changeText: receive > 0
                    ? 'dari anggota grup'
                    : 'tidak ada piutang',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: StatCard(
                label: 'Kamu harus bayar',
                value: pay > 0
                    ? '-${CurrencyFormatter.formatShort(pay)}'
                    : 'Rp0',
                valueColor: pay > 0 ? AppColors.red : AppColors.textSecondary,
                changeText: pay > 0
                    ? 'ke anggota grup'
                    : 'lunas / tidak ada utang',
              ),
            ),
          ],
        );
      },
    );
  }
}

class TransactionListCard extends ConsumerWidget {
  final List<Expense> expenses;
  final List<Member> members;
  final List<Settlement> settlements;
  final String activeGroupId;
  final VoidCallback onShowAll;

  const TransactionListCard({
    super.key,
    required this.expenses,
    required this.members,
    required this.settlements,
    required this.activeGroupId,
    required this.onShowAll,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latestExpenses = expenses.take(5).toList();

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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Transaksi Terbaru', style: AppTextStyles.cardTitle),
                if (expenses.length > 5)
                  GestureDetector(
                    onTap: onShowAll,
                    child: Text(
                      'Lihat semua',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.green,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          if (latestExpenses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Belum ada transaksi di grup ini',
                  style: AppTextStyles.meta,
                ),
              ),
            )
          else
            ...latestExpenses.map((exp) {
              return TransactionTile(
                expense: exp,
                members: members,
                onDelete: () {
                  ref
                      .read(expenseListProvider(activeGroupId).notifier)
                      .deleteExpense(exp.id);
                },
              );
            }),

          if (settlements.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.white.withValues(alpha: 0.01),
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: AppColors.green, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'REKOMENDASI SETTLEMENT',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.green,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${settlements.length} transfer minimum',
                    style: AppTextStyles.meta.copyWith(color: AppColors.green),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: settlements.map((s) {
                  return SettlementRow(settlement: s);
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class MemberBalanceCard extends StatelessWidget {
  final List<Member> members;
  final Map<String, double> netBalance;
  final VoidCallback onManageMembers;

  const MemberBalanceCard({
    super.key,
    required this.members,
    required this.netBalance,
    required this.onManageMembers,
  });

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Saldo Anggota', style: AppTextStyles.cardTitle),
                GestureDetector(
                  onTap: onManageMembers,
                  child: const Icon(
                    Icons.settings_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          if (members.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Belum ada anggota', style: AppTextStyles.meta),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: members.length,
              itemBuilder: (context, index) {
                final member = members[index];
                final balance = netBalance[member.id] ?? 0.0;
                return MemberBalanceTile(
                  member: member,
                  balance: balance,
                  colorIndex: index,
                );
              },
            ),
        ],
      ),
    );
  }
}
