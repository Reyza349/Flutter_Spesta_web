import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Animasi 3D — tiga koin berputar (Balance Engine).
/// CustomPainter merender: grid, partikel, koin elips, glow ring, label.
class CoinCanvasWidget extends StatefulWidget {
  const CoinCanvasWidget({super.key});

  @override
  State<CoinCanvasWidget> createState() => _CoinCanvasWidgetState();
}

class _CoinCanvasWidgetState extends State<CoinCanvasWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A0F0A), Color(0xFF0D1A0D)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGreen, width: 0.5),
      ),
      child: Stack(
        children: [
          // Canvas animation
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              return CustomPaint(
                painter: _CoinPainter(t: _controller.value * 2 * pi),
                child: const SizedBox.expand(),
              );
            },
          ),
          // Labels
          const Positioned(
            bottom: 12,
            left: 16,
            child: Text(
              'Balance Engine',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.green,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
                fontFamily: 'Inter',
              ),
            ),
          ),
          const Positioned(
            bottom: 12,
            right: 16,
            child: Text(
              '100% lokal · no server',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoinPainter extends CustomPainter {
  final double t;

  _CoinPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    _drawParticles(canvas, size);
    _drawCoins(canvas, size);
    _drawTitle(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.04)
      ..strokeWidth = 0.5;

    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawParticles(Canvas canvas, Size size) {
    final rand = Random(42);
    final paint = Paint();

    for (int i = 0; i < 18; i++) {
      final baseX = rand.nextDouble() * size.width;
      final baseY = rand.nextDouble() * size.height;
      final dx = sin(t + i * 0.7) * 3;
      final dy = cos(t * 0.8 + i * 0.5) * 3;

      paint.color = const Color(
        0xFF00E676,
      ).withValues(alpha: 0.15 + rand.nextDouble() * 0.2);
      canvas.drawCircle(
        Offset((baseX + dx) % size.width, (baseY + dy) % size.height),
        rand.nextDouble() * 1.5 + 0.5,
        paint,
      );
    }
  }

  void _drawCoins(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.25, size.height * 0.52),
      Offset(size.width * 0.50, size.height * 0.48),
      Offset(size.width * 0.75, size.height * 0.52),
    ];
    const labels = ['円 JPY', 'Rp IDR', '\$ USD'];
    const colors = [Color(0xFF00C853), Color(0xFF1A5C38), Color(0xFF007D3A)];
    const labelColors = [
      Color(0xFF0A0A0A),
      Color(0xFF00E676),
      Color(0xFFB9F5D0),
    ];
    const phases = [0.0, 2.1, 4.2];

    // Dashed lines between coins
    _drawDashedLine(canvas, positions[0], positions[1]);
    _drawDashedLine(canvas, positions[1], positions[2]);

    // Glow ring on center coin
    final pulse = 0.5 + 0.5 * sin(t * 2);
    final glowPaint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.04 + pulse * 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(positions[1], 42 + pulse * 4, glowPaint);

    for (int i = 0; i < 3; i++) {
      _drawSingleCoin(
        canvas,
        positions[i],
        38,
        t + phases[i],
        colors[i],
        labelColors[i],
        labels[i],
      );
    }
  }

  void _drawSingleCoin(
    Canvas canvas,
    Offset center,
    double rx,
    double angle,
    Color color,
    Color labelColor,
    String label,
  ) {
    const ry = 14.0;
    final ry2 = (ry * sin(angle).abs()).clamp(2.0, ry);

    // Shadow
    final shadowPaint = Paint()..color = const Color(0xFF0D2A1A);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry2 * 2),
      shadowPaint,
    );

    // Coin side (thickness)
    final sidePaint = Paint()..color = color.withValues(alpha: 0.6);
    canvas.drawRect(
      Rect.fromLTWH(center.dx - rx, center.dy - 4, rx * 2, 4),
      sidePaint,
    );

    // Coin top surface
    final coinPaint = Paint()..color = color;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry2 * 2),
      coinPaint,
    );

    // Border
    final borderPaint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry2 * 2),
      borderPaint,
    );

    // Label on coin
    if (ry2 > 8) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: labelColor,
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _drawDashedLine(Canvas canvas, Offset from, Offset to) {
    final paint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.15)
      ..strokeWidth = 0.8;

    const dashLen = 4.0;
    const gapLen = 5.0;
    final total = (to - from).distance;
    final dir = (to - from) / total;

    double d = 0;
    while (d < total) {
      final end = (d + dashLen).clamp(0.0, total);
      canvas.drawLine(from + dir * d, from + dir * end, paint);
      d += dashLen + gapLen;
    }
  }

  void _drawTitle(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(
        text: 'Multi-Currency Converter',
        style: TextStyle(
          color: const Color(0xFF00E676).withValues(alpha: 0.7),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, 14));
  }

  @override
  bool shouldRepaint(_CoinPainter old) => old.t != t;
}
