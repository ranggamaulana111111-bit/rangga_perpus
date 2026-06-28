import 'package:flutter/material.dart';
/// Razor‑thin progress bar with a soft neon glow.
///
/// [progress] 0.0 – 1.0. [glowColor] defaults to cyan (tertiary).
/// Thickness is 2 px, glow extends ~8 px below.
class GlowProgressBar extends StatelessWidget {
  final double progress;
  final Color trackColor;
  final Color glowColor;
  final double height;
  final double glowRadius;

  const GlowProgressBar({
    super.key,
    required this.progress,
    this.trackColor = const Color(0x1FFFFFFF),
    this.glowColor = const Color(0xFF45A29E),
    this.height = 2.0,
    this.glowRadius = 6.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height + glowRadius),
      painter: _GlowBarPainter(
        progress: progress.clamp(0.0, 1.0),
        trackColor: trackColor,
        glowColor: glowColor,
        barHeight: height,
        glowRadius: glowRadius,
      ),
    );
  }
}

class _GlowBarPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color glowColor;
  final double barHeight;
  final double glowRadius;

  _GlowBarPainter({
    required this.progress,
    required this.trackColor,
    required this.glowColor,
    required this.barHeight,
    required this.glowRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    // Track
    final trackPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.height / 2 - barHeight / 2, size.width, barHeight),
        const Radius.circular(1),
      ));
    paint.color = trackColor;
    canvas.drawPath(trackPath, paint);

    // Glow
    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final glowW = size.width * progress;
    if (glowW > 0) {
      glowPaint.color = glowColor.withAlpha(40);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, size.height / 2 - barHeight, glowW, barHeight * 2),
          const Radius.circular(2),
        ),
        glowPaint,
      );
    }

    // Bar
    final barPaint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;
    barPaint.color = glowColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
            0, size.height / 2 - barHeight / 2, glowW, barHeight),
        const Radius.circular(1),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(_GlowBarPainter old) => old.progress != progress;
}
