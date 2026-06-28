import 'package:flutter/material.dart';
import '../theme/app_curves.dart';

/// Wraps a child with a scale + glow animation on hover/touch.
/// Every interactive element should use this for premium tactility.
class HoverWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleBegin;
  final double scaleEnd;
  final double glowOpacity;
  final Color? glowColor;
  final EdgeInsetsGeometry? margin;

  const HoverWidget({
    super.key,
    required this.child,
    this.onTap,
    this.scaleBegin = 1.0,
    this.scaleEnd = 1.04,
    this.glowOpacity = 0.12,
    this.glowColor,
    this.margin,
  });

  @override
  State<HoverWidget> createState() => _HoverWidgetState();
}

class _HoverWidgetState extends State<HoverWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppCurves.durationNormal,
    );
    _scaleAnim = Tween<double>(
      begin: widget.scaleBegin,
      end: widget.scaleEnd,
    ).animate(CurvedAnimation(parent: _ctrl, curve: AppCurves.premiumSpring));
    _glowAnim = Tween<double>(begin: 0.0, end: widget.glowOpacity).animate(
      CurvedAnimation(parent: _ctrl, curve: AppCurves.glassFade),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glow = widget.glowColor ?? Theme.of(context).colorScheme.tertiary;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      child: MouseRegion(
        onEnter: (_) => _ctrl.forward(),
        onExit: (_) => _ctrl.reverse(),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, _) {
            return RepaintBoundary(
              child: Transform.scale(
                scale: _scaleAnim.value,
                child: Container(
                  margin: widget.margin,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: glow.withAlpha(
                          ((_glowAnim.value * 60).round()).clamp(0, 255),
                        ),
                        blurRadius: 12 + _glowAnim.value * 12,
                        spreadRadius: _glowAnim.value * 2,
                      ),
                    ],
                  ),
                  child: widget.child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
