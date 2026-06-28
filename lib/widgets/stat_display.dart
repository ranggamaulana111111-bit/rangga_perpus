import 'package:flutter/material.dart';
import '../theme/app_sizes.dart';

/// Pillar-style stat display: icon → value → label.
class StatDisplay extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? valueColor;
  final Color? iconColor;

  const StatDisplay({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.valueColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: AppSizes.iconLg,
          color: iconColor ?? cs.primary,
        ),
        SizedBox(height: AppSizes.spaceXs),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: valueColor ?? cs.onSurface,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
        ),
        SizedBox(height: AppSizes.spaceXxs),
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: cs.onSurface.withAlpha(153),
                letterSpacing: 1.0,
                fontSize: 9,
              ),
        ),
      ],
    );
  }
}
