import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/settlement_provider.dart';
import '../../domain/providers/expense_provider.dart';

/// Navigasi sidebar aktif
enum SidebarPage { dashboard, transaksi, anggota, analitik, ekspor }

final activeSidebarProvider = StateProvider<SidebarPage>(
  (ref) => SidebarPage.dashboard,
);

/// Sidebar 220px: navigation menu, grup list, smart settlement hint.
class SidebarWidget extends ConsumerWidget {
  const SidebarWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activePage = ref.watch(activeSidebarProvider);
    final groups = ref.watch(groupListProvider);
    final activeGroupId = ref.watch(activeGroupIdProvider);

    // Count settlements for hint
    int settlementCount = 0;
    if (activeGroupId != null) {
      final settlements = ref.watch(settlementProvider(activeGroupId));
      settlementCount = settlements.length;
    }

    return Container(
      width: 220,
      color: AppColors.topBar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Border kanan
          // Dihandle oleh parent
          const SizedBox(height: 16),

          // Section: Menu
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text('MENU', style: AppTextStyles.sectionLabel),
          ),
          const SizedBox(height: 2),

          _SidebarItem(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            isActive: activePage == SidebarPage.dashboard,
            onTap: () => ref.read(activeSidebarProvider.notifier).state =
                SidebarPage.dashboard,
          ),
          _SidebarItem(
            icon: Icons.receipt_long_outlined,
            label: 'Transaksi',
            isActive: activePage == SidebarPage.transaksi,
            badge: activeGroupId != null
                ? ref
                      .watch(expenseListProvider(activeGroupId))
                      .length
                      .toString()
                : null,
            onTap: () => ref.read(activeSidebarProvider.notifier).state =
                SidebarPage.transaksi,
          ),
          _SidebarItem(
            icon: Icons.group_outlined,
            label: 'Anggota',
            isActive: activePage == SidebarPage.anggota,
            onTap: () => ref.read(activeSidebarProvider.notifier).state =
                SidebarPage.anggota,
          ),
          _SidebarItem(
            icon: Icons.donut_small_outlined,
            label: 'Analitik',
            isActive: activePage == SidebarPage.analitik,
            onTap: () => ref.read(activeSidebarProvider.notifier).state =
                SidebarPage.analitik,
          ),
          _SidebarItem(
            icon: Icons.picture_as_pdf_outlined,
            label: 'Ekspor PDF',
            isActive: activePage == SidebarPage.ekspor,
            onTap: () => ref.read(activeSidebarProvider.notifier).state =
                SidebarPage.ekspor,
          ),

          const SizedBox(height: 16),

          // Section: Grup Aktif
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text('GRUP AKTIF', style: AppTextStyles.sectionLabel),
          ),
          const SizedBox(height: 2),

          ...groups.asMap().entries.map((entry) {
            final index = entry.key;
            final group = entry.value;
            final isActive = group.id == activeGroupId;
            final dotColors = [
              AppColors.green,
              AppColors.catTransport,
              AppColors.catTicket,
              AppColors.catHotel,
            ];
            return _GroupChip(
              name: '${group.emoji} ${group.name}',
              dotColor: dotColors[index % dotColors.length],
              isActive: isActive,
              onTap: () {
                ref.read(activeGroupIdProvider.notifier).state = group.id;
                ref.read(activeSidebarProvider.notifier).state =
                    SidebarPage.dashboard;
              },
            );
          }),

          const Spacer(),

          // Smart Settlement Hint Card
          if (settlementCount > 0)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface3,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderGreen, width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '💡 Smart Settlement',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$settlementCount transfer untuk melunasi semua utang',
                      style: AppTextStyles.meta.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () =>
                          ref.read(activeSidebarProvider.notifier).state =
                              SidebarPage.dashboard,
                      child: Text(
                        'Lihat Saran →',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final String? badge;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    this.badge,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.greenBgSidebar
                : _hovering
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.transparent,
            border: Border(
              left: BorderSide(
                color: widget.isActive ? AppColors.green : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: widget.isActive
                    ? AppColors.green
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.label,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: widget.isActive
                        ? AppColors.green
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (widget.badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.greenMuted,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.badge!,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.green,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupChip extends StatefulWidget {
  final String name;
  final Color dotColor;
  final bool isActive;
  final VoidCallback onTap;

  const _GroupChip({
    required this.name,
    required this.dotColor,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_GroupChip> createState() => _GroupChipState();
}

class _GroupChipState extends State<_GroupChip> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.surface3
                : _hovering
                ? Colors.white.withValues(alpha: 0.02)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.name,
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.isActive
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
