import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../theme/app_curves.dart';

/// True glassmorphism container with BackdropFilter blur.
/// Use as a frosted glass surface for cards, panels, overlays.
class GlassContainer extends StatelessWidget {
  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final double? width;
  final double borderRadius;
  final double blurIntensity;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    this.child,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.borderRadius = AppSizes.radiusMd,
    this.blurIntensity = 8,
    this.backgroundColor,
    this.borderColor,
    this.boxShadow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.glassBg;
    final border = borderColor ?? AppColors.glassBorder;
    final shadows = boxShadow ??
        [
          BoxShadow(
            color: Colors.black.withAlpha(80),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ];

    final surface = Container(
      height: height,
      width: width,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: 1),
        color: bg,
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: _backdrop(surface, borderRadius, bg, border, shadows),
      );
    }

    return _backdrop(surface, borderRadius, bg, border, shadows);
  }

  Widget _backdrop(
    Widget surface,
    double radius,
    Color bg,
    Color border,
    List<BoxShadow> shadows,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: blurIntensity,
          sigmaY: blurIntensity,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border, width: 1),
            color: bg,
            boxShadow: shadows,
          ),
          child: surface,
        ),
      ),
    );
  }
}

/// Hover-reactive glass card with scale + glow animation.
class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? accentColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppSizes.radiusMd,
    this.onTap,
    this.accentColor,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard>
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
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _ctrl, curve: AppCurves.premiumSpring),
    );
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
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
    final accent = widget.accentColor ?? Theme.of(context).colorScheme.primary;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: GlassContainer(
            margin: widget.margin,
            padding: widget.padding,
            borderRadius: widget.borderRadius,
            borderColor: AppColors.glassBorder,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(80),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: accent.withAlpha(
                  ((_glowAnim.value * 12).round()).clamp(0, 255),
                ),
                blurRadius: 6 + _glowAnim.value * 6,
                offset: const Offset(0, 2),
              ),
            ],
            onTap: widget.onTap,
            child: MouseRegion(
              onEnter: (_) => _ctrl.forward(),
              onExit: (_) => _ctrl.reverse(),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}
