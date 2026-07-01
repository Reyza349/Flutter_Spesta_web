import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/group.dart';
import '../../data/models/member.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/settlement_provider.dart';
import '../widgets/sidebar_widget.dart';

class MemberScreen extends ConsumerStatefulWidget {
  final String groupId;

  const MemberScreen({super.key, required this.groupId});

  @override
  ConsumerState<MemberScreen> createState() => _MemberScreenState();
}

class _MemberScreenState extends ConsumerState<MemberScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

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

    final netBalance = ref.watch(netBalanceProvider(widget.groupId));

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
                              child: _buildMainContent(group, netBalance),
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
                        child: _buildMainContent(group, netBalance),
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

  Widget _buildMainContent(Group group, Map<String, double> netBalance) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page Header
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Daftar Anggota', style: AppTextStyles.displayLarge),
            SizedBox(height: 2),
            Text(
              'Kelola anggota grup dan pantau saldo masing-masing.',
              style: AppTextStyles.meta,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Add Member Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Form(
            key: _formKey,
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nameController,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Nama anggota baru...',
                      hintStyle: AppTextStyles.meta,
                      filled: true,
                      fillColor: AppColors.surface3,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama tidak boleh kosong';
                      }
                      if (group.members.any(
                        (m) =>
                            m.name.toLowerCase() == value.trim().toLowerCase(),
                      )) {
                        return 'Nama anggota sudah ada';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ref
                          .read(groupListProvider.notifier)
                          .addMember(group.id, _nameController.text.trim());
                      _nameController.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Anggota berhasil ditambahkan'),
                          backgroundColor: AppColors.green,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: const Color(0xFF0A0A0A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Tambah',
                    style: AppTextStyles.bodySmallBold.copyWith(
                      color: const Color(0xFF0A0A0A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Members List/Grid
        Expanded(
          child: group.members.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada anggota di grup ini.',
                    style: AppTextStyles.meta,
                  ),
                )
              : ListView.builder(
                  itemCount: group.members.length,
                  itemBuilder: (context, index) {
                    final member = group.members[index];
                    final balance = netBalance[member.id] ?? 0.0;
                    final idx = index % AppColors.avatarColors.length;
                    final avatarColor = AppColors.avatarColors[idx];
                    final avatarBg = AppColors.avatarBgColors[idx];

                    final isPositive = balance > 0.01;
                    final isNegative = balance < -0.01;
                    final statusText = isPositive
                        ? 'Akan menerima'
                        : isNegative
                        ? 'Perlu membayar'
                        : 'Lunas';
                    final statusColor = isPositive
                        ? AppColors.green
                        : isNegative
                        ? AppColors.red
                        : AppColors.textSecondary;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: avatarBg,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              member.initials,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: avatarColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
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
                                const SizedBox(height: 2),
                                Text(
                                  statusText,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                CurrencyFormatter.formatBalance(balance),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.red,
                              size: 20,
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: AppColors.surface,
                                  title: const Text(
                                    'Hapus Anggota',
                                    style: AppTextStyles.titleMedium,
                                  ),
                                  content: Text(
                                    'Apakah Anda yakin ingin menghapus ${member.name} dari grup?',
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                  actions: [
                                    TextButton(
                                      child: const Text(
                                        'Batal',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                    ),
                                    TextButton(
                                      child: const Text(
                                        'Hapus',
                                        style: TextStyle(color: AppColors.red),
                                      ),
                                      onPressed: () {
                                        ref
                                            .read(groupListProvider.notifier)
                                            .removeMember(group.id, member.id);
                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '${member.name} berhasil dihapus',
                                            ),
                                            backgroundColor: AppColors.red,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
