import 'package:flutter/material.dart';
import '../theme/app_sizes.dart';

/// Metallic gold‑gradient badge for "Limited", "Exclusive" or "Premium".
///
/// Renders a small pill with the classic luxury foil gradient:
/// `#BF953F → #FCF6BA → #B38728`.
class PremiumBadge extends StatelessWidget {
  final String label;
  final double fontSize;
  final EdgeInsets padding;

  static const _goldGradient = LinearGradient(
    colors: [Color(0xFFBF953F), Color(0xFFFCF6BA), Color(0xFFB38728)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  const PremiumBadge({
    super.key,
    required this.label,
    this.fontSize = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  });

  factory PremiumBadge.premium() =>
      const PremiumBadge(label: 'PREMIUM');
  factory PremiumBadge.limited() =>
      const PremiumBadge(label: 'LIMITED');
  factory PremiumBadge.exclusive() =>
      const PremiumBadge(label: 'EXCLUSIVE');

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: _goldGradient,
        borderRadius: BorderRadius.circular(AppSizes.radiusXs),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: const Color(0xFF1A1200),
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
