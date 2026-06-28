import 'package:flutter/material.dart';

/// Sweeps a metallic light-streak across [child] using [ShaderMask].
///
/// The gradient behaves like a physical foil finish — a bright band
/// that travels diagonally from top‑left to bottom‑right over [period].
///
/// [sheenColor] defaults to gold; pass `Colors.white70` for silver.
/// [opacity] controls the peak brightness of the sweep.
class HolographicSheen extends StatefulWidget {
  final Widget child;
  final Color sheenColor;
  final double opacity;
  final Duration period;

  const HolographicSheen({
    super.key,
    required this.child,
    this.sheenColor = const Color(0xFFFCF6BA),
    this.opacity = 0.25,
    this.period = const Duration(seconds: 6),
  });

  @override
  State<HolographicSheen> createState() => _HolographicSheenState();
}

class _HolographicSheenState extends State<HolographicSheen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.period)
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final t = _ctrl.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [
                (t - 0.3).clamp(0.0, 1.0),
                (t - 0.15).clamp(0.0, 1.0),
                t.clamp(0.0, 1.0),
                (t + 0.15).clamp(0.0, 1.0),
                (t + 0.3).clamp(0.0, 1.0),
              ],
              colors: [
                Colors.transparent,
                widget.sheenColor.withAlpha(0),
                widget.sheenColor.withAlpha(
                  (widget.opacity * 255).round(),
                ),
                widget.sheenColor.withAlpha(0),
                Colors.transparent,
              ],
            ).createShader(bounds);
          },
          child: child!,
        );
      },
      child: widget.child,
    );
  }
}
