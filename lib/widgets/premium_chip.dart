import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

/// Colored pill chip with icon and status mapping.
class PremiumChip extends StatelessWidget {
  final String label;
  final PremiumChipStyle style;
  final IconData? icon;
  final double fontSize;

  const PremiumChip({
    super.key,
    required this.label,
    this.style = PremiumChipStyle.neutral,
    this.icon,
    this.fontSize = 10,
  });

  factory PremiumChip.cyan(String label, {IconData? icon}) =>
      PremiumChip(label: label, style: PremiumChipStyle.cyan, icon: icon);

  factory PremiumChip.gold(String label, {IconData? icon}) =>
      PremiumChip(label: label, style: PremiumChipStyle.gold, icon: icon);

  factory PremiumChip.error(String label, {IconData? icon}) =>
      PremiumChip(label: label, style: PremiumChipStyle.error, icon: icon);

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.spaceSm,
        vertical: AppSizes.spaceXxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            SizedBox(width: AppSizes.spaceXs),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, Color) get _colors {
    return switch (style) {
      PremiumChipStyle.cyan => (
          AppColors.cyan.withAlpha(30),
          AppColors.cyan,
          AppColors.cyan.withAlpha(60),
        ),
      PremiumChipStyle.gold => (
          AppColors.teal.withAlpha(30),
          AppColors.teal,
          AppColors.teal.withAlpha(60),
        ),
      PremiumChipStyle.error => (
          AppColors.error.withAlpha(30),
          AppColors.error,
          AppColors.error.withAlpha(60),
        ),
      PremiumChipStyle.green => (
          AppColors.success.withAlpha(30),
          AppColors.success,
          AppColors.success.withAlpha(60),
        ),
      PremiumChipStyle.neutral => (
          AppColors.glassBg,
          AppColors.textSecondary,
          AppColors.glassBorder,
        ),
    };
  }
}

/// Map a reading status to the matching chip style.
PremiumChipStyle statusToChipStyle(String status) {
  return switch (status) {
    'Sudah Dibaca' => PremiumChipStyle.green,
    'Sedang Dibaca' => PremiumChipStyle.cyan,
    _ => PremiumChipStyle.neutral,
  };
}

enum PremiumChipStyle { neutral, cyan, gold, error, green }
