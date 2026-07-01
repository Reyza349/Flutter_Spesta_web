import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_text_styles.dart';
import 'data/models/group.dart';
import 'data/models/member.dart';
import 'data/models/expense.dart';

import 'domain/providers/group_provider.dart';
import 'presentation/widgets/sidebar_widget.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/all_transactions_screen.dart';
import 'presentation/screens/member_screen.dart';
import 'presentation/screens/analytics_screen.dart';
import 'presentation/screens/export_screen.dart';

class SpestaApp extends ConsumerStatefulWidget {
  const SpestaApp({super.key});

  @override
  ConsumerState<SpestaApp> createState() => _SpestaAppState();
}

class _SpestaAppState extends ConsumerState<SpestaApp> {
  final _newGroupNameController = TextEditingController();
  final _newGroupEmojiController = TextEditingController();
  final _newGroupFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Seeder Hive dijalankan setelah frame pertama agar Hive boxes sudah siap.
    // Hive seeder dipanggil dari app init (optional),
    // namun untuk MVP: tidak dipaksa di sini.
  }

  @override
  void dispose() {
    _newGroupNameController.dispose();
    _newGroupEmojiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(groupListProvider);
    final activeGroupId = ref.watch(activeGroupIdProvider);

    // Auto select first group on app startup if available
    if (activeGroupId == null && groups.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(activeGroupIdProvider.notifier).state = groups.first.id;
      });
    }

    Widget content;

    if (groups.isEmpty) {
      content = _buildWelcomeScreen();
    } else if (activeGroupId == null) {
      content = const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.green)),
      );
    } else {
      final activePage = ref.watch(activeSidebarProvider);

      Widget pageContent;
      switch (activePage) {
        case SidebarPage.dashboard:
          pageContent = DashboardScreen(groupId: activeGroupId);
          break;
        case SidebarPage.transaksi:
          pageContent = AllTransactionsScreen(groupId: activeGroupId);
          break;
        case SidebarPage.anggota:
          pageContent = MemberScreen(groupId: activeGroupId);
          break;
        case SidebarPage.analitik:
          pageContent = AnalyticsScreen(groupId: activeGroupId);
          break;
        case SidebarPage.ekspor:
          pageContent = ExportScreen(groupId: activeGroupId);
          break;
      }

      content = Scaffold(
        key: const ValueKey('main_layout_scaffold'),
        drawer: const Drawer(
          backgroundColor: AppColors.topBar,
          child: SidebarWidget(),
        ),
        body: pageContent,
      );
    }

    return MaterialApp(
      title: 'Spesta — Smart Split Bill',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.green,
          surface: AppColors.surface,
          error: AppColors.red,
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: content,
    );
  }

  Widget _buildWelcomeScreen() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Form(
              key: _newGroupFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text('💚', style: TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Spesta',
                    style: AppTextStyles.displayLarge.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Smart Split Bill & Expense Organizer',
                    style: AppTextStyles.meta,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('NAMA GRUP BARU', style: AppTextStyles.label),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _newGroupNameController,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Misal: Liburan Lombok, Kos Teman',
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
                        return 'Nama grup tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('EMOJI GRUP', style: AppTextStyles.label),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _newGroupEmojiController,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Misal: 🏝, 🏠, 🍔',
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
                        return 'Emoji tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_newGroupFormKey.currentState!.validate()) {
                          ref
                              .read(groupListProvider.notifier)
                              .createGroup(
                                _newGroupNameController.text.trim(),
                                _newGroupEmojiController.text.trim(),
                              );
                          _newGroupNameController.clear();
                          _newGroupEmojiController.clear();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: const Color(0xFF0A0A0A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Buat Grup Pertama',
                        style: AppTextStyles.bodySmallBold.copyWith(
                          color: const Color(0xFF0A0A0A),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
