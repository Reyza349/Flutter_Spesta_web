import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';

import 'package:universal_html/html.dart' as html;
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/debt_simplifier.dart';
import '../../data/models/group.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/expense_provider.dart';
import '../../domain/providers/expense_derived_provider.dart';
import '../../domain/providers/settlement_provider.dart';
import '../widgets/sidebar_widget.dart';

class ExportScreen extends ConsumerWidget {
  final String groupId;

  const ExportScreen({super.key, required this.groupId});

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

    final settlements = ref.watch(settlementProvider(groupId));

    final totalAmount = ref.watch(expenseTotalProvider(groupId));
    final expenses = ref.watch(expenseListProvider(groupId));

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
                                context,
                                group,
                                settlements,
                                totalAmount,
                                expenses.length,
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
                          context,
                          group,
                          settlements,
                          totalAmount,
                          expenses.length,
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
    BuildContext context,
    Group group,
    List<Settlement> settlements,
    double totalAmount,
    int expensesCount,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page Header
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ekspor Laporan', style: AppTextStyles.displayLarge),
            SizedBox(height: 2),
            Text(
              'Unduh ringkasan pembagian biaya kelompok dalam format PDF.',
              style: AppTextStyles.meta,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Report Preview Container
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                width: 420,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 0.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Receipt Header
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            'SPESTA REPORT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.green,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            group.name,
                            style: AppTextStyles.displayLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dibuat pada: ${CurrencyFormatter.formatDate(DateTime.now())}',
                            style: AppTextStyles.meta,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(
                      color: AppColors.border,
                      height: 1,
                      thickness: 1,
                    ),
                    const SizedBox(height: 16),

                    // Stats Details
                    _buildPreviewRow(
                      'Total Anggota',
                      '${group.members.length} orang',
                    ),
                    _buildPreviewRow('Total Transaksi', '$expensesCount kali'),
                    _buildPreviewRow(
                      'Total Pengeluaran',
                      CurrencyFormatter.format(totalAmount),
                    ),
                    const SizedBox(height: 16),
                    const Divider(
                      color: AppColors.border,
                      height: 1,
                      thickness: 1,
                    ),
                    const SizedBox(height: 16),

                    // Settlement List Title
                    Text(
                      'Rencana Transfer Pelunasan:',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Settlements list
                    if (settlements.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            'Semua transaksi lunas. Tidak ada transfer yang diperlukan.',
                            style: AppTextStyles.meta.copyWith(
                              color: AppColors.green,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      ...settlements.map((s) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Text(
                                s.from.name,
                                style: AppTextStyles.bodyMedium,
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward,
                                size: 12,
                                color: AppColors.green,
                              ),
                              const SizedBox(width: 6),
                              Text(s.to.name, style: AppTextStyles.bodyMedium),
                              const Spacer(),
                              Text(
                                CurrencyFormatter.format(s.amount),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 32),

                    // Download Button
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _exportPdf(group.name, settlements, totalAmount),
                        icon: const Icon(
                          Icons.file_download_outlined,
                          size: 18,
                          color: Color(0xFF0A0A0A),
                        ),
                        label: const Text('Unduh PDF'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: const Color(0xFF0A0A0A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.meta),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(
    String groupName,
    List<Settlement> settlements,
    double totalAmount,
  ) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Spesta — Smart Split Bill Report',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                    pw.Text(
                      'Tanggal: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Laporan Pembagian Biaya',
                style: const pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Grup: $groupName',
                style: const pw.TextStyle(fontSize: 16),
              ),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 12),
              pw.Text(
                'Total Pengeluaran Grup: Rp${totalAmount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
              ),
              pw.SizedBox(height: 24),
              pw.Text(
                'Rencana Transfer Penyelesaian:',
                style: const pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              if (settlements.isEmpty)
                pw.Text(
                  'Semua transaksi lunas. Tidak ada transfer yang diperlukan.',
                  style: const pw.TextStyle(color: PdfColors.green),
                )
              else
                ...settlements.map((s) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Row(
                      children: [
                        pw.Bullet(),
                        pw.SizedBox(width: 6),
                        pw.Text(
                          '${s.from.name} transfer ke ${s.to.name} sebesar ',
                          style: const pw.TextStyle(fontSize: 13),
                        ),
                        pw.Text(
                          'Rp${s.amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                          style: const pw.TextStyle(
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              pw.Spacer(),
              pw.Divider(),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Dibuat secara instan oleh Spesta Web App (100% lokal)',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey500,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    final Uint8List bytes = await doc.save();

    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);

    final safeName = groupName
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9\-\_\s]'), '')
        .replaceAll(' ', '_');

    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = url
      ..download = 'spesta_${safeName.isEmpty ? 'group' : safeName}.pdf';

    html.document.body?.append(anchor);
    anchor.click();
    anchor.remove();

    html.Url.revokeObjectUrl(url);
  }
}
