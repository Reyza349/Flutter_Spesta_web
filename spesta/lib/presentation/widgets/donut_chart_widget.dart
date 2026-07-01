import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';

/// Donut chart widget untuk kategori pengeluaran.
/// Menggunakan CustomPainter (tanpa fl_chart) agar lebih ringan.
class DonutChartWidget extends StatelessWidget {
  final Map<String, double> breakdown;

  const DonutChartWidget({super.key, required this.breakdown});

  @override
  Widget build(BuildContext context) {
    final total = breakdown.values.fold(0.0, (a, b) => a + b);
    if (total == 0) {
      return Container(
        height: 120,
        alignment: Alignment.center,
        child: const Text('Belum ada data', style: AppTextStyles.meta),
      );
    }

    // Sort by value desc
    final sorted = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Donut chart SVG-like with CustomPaint
          SizedBox(
            width: 90,
            height: 90,
            child: CustomPaint(
              painter: _DonutPainter(
                segments: sorted.map((e) => e.value / total).toList(),
                colors: sorted.map((e) => _categoryColor(e.key)).toList(),
                centerText: CurrencyFormatter.formatShort(
                  total,
                ).replaceFirst('+', ''),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Legend
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final entry in sorted)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _categoryColor(entry.key),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _categoryLabel(entry.key),
                            style: AppTextStyles.meta,
                          ),
                        ),
                        Text(
                          '${(entry.value / total * 100).round()}%',
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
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

  String _categoryLabel(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
        return 'Makanan';
      case 'transportasi':
        return 'Transport';
      case 'akomodasi':
        return 'Akomodasi';
      case 'tiket':
        return 'Tiket';
      default:
        return category;
    }
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> segments;
  final List<Color> colors;
  final String centerText;

  _DonutPainter({
    required this.segments,
    required this.colors,
    required this.centerText,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 7;
    const strokeWidth = 14.0;

    // Background ring
    final bgPaint = Paint()
      ..color = AppColors.surface3
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // Segments
    double startAngle = -pi / 2; // start from top
    for (int i = 0; i < segments.length; i++) {
      final sweepAngle = segments[i] * 2 * pi;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.02, // small gap between segments
        false,
        paint,
      );
      startAngle += sweepAngle;
    }

    // Center text
    final tp = TextPainter(
      text: TextSpan(
        text: centerText,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          fontFamily: 'Inter',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.segments != segments || old.colors != colors;
}
