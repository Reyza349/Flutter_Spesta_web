import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/group.dart';
import '../../data/models/expense.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/expense_provider.dart';
import '../widgets/sidebar_widget.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_screen.dart';

class AllTransactionsScreen extends ConsumerStatefulWidget {
  final String groupId;

  const AllTransactionsScreen({super.key, required this.groupId});

  @override
  ConsumerState<AllTransactionsScreen> createState() =>
      _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends ConsumerState<AllTransactionsScreen> {
  String _searchQuery = '';
  String _selectedFilterCategory = 'Semua';

  final List<String> _filterCategories = [
    'Semua',
    'Makanan',
    'Transportasi',
    'Akomodasi',
    'Tiket',
    'Lainnya',
  ];

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(groupListProvider);
    final group = groups.firstWhere(
      (g) => g.id == widget.groupId,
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

    final expenses = ref.watch(expenseListProvider(widget.groupId));

    // Apply search and category filter
    final filteredExpenses = expenses.where((exp) {
      final matchesSearch = exp.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesCategory =
          _selectedFilterCategory == 'Semua' ||
          exp.category.toLowerCase() == _selectedFilterCategory.toLowerCase();
      return matchesSearch && matchesCategory;
    }).toList();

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
                              child: _buildMainContent(group, filteredExpenses),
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
                        child: _buildMainContent(group, filteredExpenses),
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

  Widget _buildMainContent(Group group, List<Expense> filteredExpenses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daftar Transaksi', style: AppTextStyles.displayLarge),
                SizedBox(height: 2),
                Text(
                  'Semua pengeluaran kelompok tercatat di sini.',
                  style: AppTextStyles.meta,
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddExpenseDialog(context, group.id),
              icon: const Icon(Icons.add, size: 14, color: Color(0xFF0A0A0A)),
              label: const Text('Tambah Transaksi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: const Color(0xFF0A0A0A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                textStyle: AppTextStyles.bodySmallBold.copyWith(fontSize: 12),
                elevation: 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Filter and Search Row
        Row(
          children: [
            Expanded(
              child: TextFormField(
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Cari judul transaksi...',
                  hintStyle: AppTextStyles.meta,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                      width: 0.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                      width: 0.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filterCategories.map((cat) {
              final isSelected = _selectedFilterCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    cat,
                    style: AppTextStyles.label.copyWith(
                      color: isSelected
                          ? const Color(0xFF0A0A0A)
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.green,
                  backgroundColor: AppColors.surface,
                  checkmarkColor: const Color(0xFF0A0A0A),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedFilterCategory = cat;
                      });
                    }
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? AppColors.green : AppColors.border,
                      width: 0.5,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Transactions list Card
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: filteredExpenses.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada transaksi ditemukan',
                      style: AppTextStyles.meta,
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredExpenses.length,
                    itemBuilder: (context, index) {
                      final exp = filteredExpenses[index];
                      return TransactionTile(
                        expense: exp,
                        members: group.members,
                        onDelete: () {
                          ref
                              .read(expenseListProvider(group.id).notifier)
                              .deleteExpense(exp.id);
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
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
