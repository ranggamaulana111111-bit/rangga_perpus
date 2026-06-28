import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_curves.dart';

/// Icon with subtle rotation + scale morph on state toggle.
/// Perfect for bottom nav, FABs, and action buttons.
class AnimatedNavIcon extends StatefulWidget {
  final IconData icon;
  final IconData? activeIcon;
  final bool isActive;
  final double size;
  final Color? color;
  final Color? activeColor;

  const AnimatedNavIcon({
    super.key,
    required this.icon,
    this.activeIcon,
    required this.isActive,
    this.size = 20,
    this.color,
    this.activeColor,
  });

  @override
  State<AnimatedNavIcon> createState() => _AnimatedNavIconState();
}

class _AnimatedNavIconState extends State<AnimatedNavIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _rotationAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppCurves.durationSlow,
    );
    _rotationAnim = Tween<double>(begin: 0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: AppCurves.premiumSpring),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _ctrl, curve: AppCurves.premiumSpring),
    );
    if (widget.isActive) _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(AnimatedNavIcon old) {
    super.didUpdateWidget(old);
    if (widget.isActive != old.isActive) {
      if (widget.isActive) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isActive
        ? (widget.activeColor ?? Theme.of(context).colorScheme.secondary)
        : (widget.color ?? Theme.of(context).colorScheme.onSurface.withAlpha(153));

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: Transform.rotate(
            angle: _rotationAnim.value * math.pi / 4,
            child: Icon(
              widget.isActive ? (widget.activeIcon ?? widget.icon) : widget.icon,
              size: widget.size,
              color: color,
            ),
          ),
        );
      },
    );
  }
}

/// Pulsing icon for premium loading/waiting states.
class PulsingIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;

  const PulsingIcon({
    super.key,
    required this.icon,
    this.size = 24,
    this.color = Colors.white,
  });

  @override
  State<PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<PulsingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppCurves.durationSlow,
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _ctrl, curve: AppCurves.premiumSpring),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, _) {
        return Transform.scale(
          scale: _pulseAnim.value,
          child: Icon(widget.icon, size: widget.size, color: widget.color),
        );
      },
    );
  }
}
