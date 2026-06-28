import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Non-distracting animated background for the digital library.
///
/// Renders two layers isolated behind a [RepaintBoundary]:
///   1. Solid [AppColors.bgDark] base coat (deep navy-teal).
///   2. Slow-orbiting translucent auroral glows (radial gradients).
///   3. Fine data particles drifting upward (flowing knowledge).
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key});

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => CustomPaint(
          size: Size.infinite,
          painter: _AmbientPainter(_ctrl.value),
        ),
      ),
    );
  }
}

class _AmbientPainter extends CustomPainter {
  final double progress;
  _AmbientPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.bgDark,
    );
    _paintGlows(canvas, size);
    _paintParticles(canvas, size);
  }

  // ─── Auroral glows ─────────────────────────────────────
  void _paintGlows(Canvas canvas, Size size) {
    const glowCount = 4;
    final seed = progress * 2 * math.pi;

    for (var i = 0; i < glowCount; i++) {
      final phase = seed + i * 1.571; // 90° apart
      final cx = size.width * (0.2 + 0.6 * (0.5 + 0.5 * math.sin(phase)));
      final cy = size.height * (0.15 + 0.7 * (0.5 + 0.5 * math.cos(phase * 0.7)));
      final radius = size.shortestSide * (0.22 + 0.18 * math.sin(phase * 0.5));

      final colors = switch (i) {
        0 => [const Color(0xFF00F5D4).withAlpha(14), const Color(0xFF00F5D4).withAlpha(0)], // teal
        1 => [const Color(0xFF48CAE4).withAlpha(12), const Color(0xFF48CAE4).withAlpha(0)], // cyan
        2 => [const Color(0xFF818CF8).withAlpha(10), const Color(0xFF818CF8).withAlpha(0)], // soft violet
        _ => [const Color(0xFF0EA5E9).withAlpha(10), const Color(0xFF0EA5E9).withAlpha(0)], // sky blue
      };

      final paint = Paint()
        ..shader = RadialGradient(colors: colors).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        );

      canvas.drawCircle(Offset(cx, cy), radius, paint);
    }
  }

  // ─── Data particles ─────────────────────────────────────
  void _paintParticles(Canvas canvas, Size size) {
    final rng = math.Random(42);
    const count = 28;

    for (var i = 0; i < count; i++) {
      final seedX = rng.nextDouble();
      final seedY = rng.nextDouble();
      final speed = 0.08 + rng.nextDouble() * 0.12;
      final sizePx = 0.8 + rng.nextDouble() * 1.4;
      final opacity = 0.04 + rng.nextDouble() * 0.06;
      final drift = rng.nextDouble() * 2 * math.pi;

      final y = ((seedY - progress * speed) % 1.0) * size.height;
      final x = (seedX + 0.02 * math.sin(progress * 2 * math.pi + drift)) * size.width;

      final paint = Paint()
        ..color = Colors.white.withAlpha((opacity * 255).round())
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), sizePx, paint);
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter old) => old.progress != progress;
}
