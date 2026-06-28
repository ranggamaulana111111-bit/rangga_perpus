import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// A single telemetry data-point row: thin vertical divider · icon · value.
///
/// Used inside [FloatingShelfCard] and carousel overlays to display
/// metadata in a driver‑dashboard aesthetic (pages, year, rating).
class TelemetryStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color? color;
  final bool showDivider;

  const TelemetryStat({
    super.key,
    required this.icon,
    required this.value,
    this.color,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDivider)
          Container(
            width: 1,
            height: 10,
            color: AppColors.glassBorder,
            margin: const EdgeInsets.only(right: 6),
          ),
        Icon(icon, size: 10, color: c),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            color: c,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

/// Row of [TelemetryStat]s separated by dividers.
class TelemetryRow extends StatelessWidget {
  final List<TelemetryStat> stats;

  const TelemetryRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: 2),
          stats[i],
        ],
      ],
    );
  }
}
