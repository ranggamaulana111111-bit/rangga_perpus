import 'package:flutter/material.dart';

/// Raw color tokens for the Cyber-Slate / Titanium luxury system.
class AppColors {
  AppColors._();

  // ─── Background — dark blue navy ───
  static const Color bgDark = Color(0xFF0B1124);
  static const Color bgMid = Color(0xFF111A32);
  static const Color bgSurface = Color(0xFF1A2442);
  static const Color bgSurfaceLight = Color(0xFF222E52);
  static const Color bgObsidian = Color(0xFF141E38);

  // ─── Text — crisp industrial ───
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // ─── Accent ───
  static const Color teal = Color(0xFF00F5D4);
  static const Color cyan = Color(0xFF48CAE4);

  // ─── Functional ───
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);

  // ─── Status ───
  static const Color statusUnread = Color(0xFF64748B);
  static const Color statusReading = Color(0xFF00F5D4);
  static const Color statusDone = Color(0xFF22C55E);

  // ─── Glass ───
  static const Color glassBg = Color(0x14F8FAFC);
  static const Color glassBorder = Color(0x1FE2E8F0);
  static const Color glassHighlight = Color(0x33FFFFFF);

  // ─── Legacy compat (colors) ───
  static const Color primary = teal;
  static const Color primaryDark = Color(0xFF00C4A8);
  static const Color secondary = teal;
  static const Color secondaryDark = Color(0xFF00C4A8);
  static const Color tertiary = cyan;
  static const Color surface = bgSurface;
  static const Color surfaceLight = bgSurfaceLight;
  static const Color red = error;

  // ─── Legacy compat (curves) ───
  static const Curve premiumCurve = Curves.easeInOutCubic;

  // ─── Legacy compat (gradients) ───
  static final LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x0AF8FAFC), Color(0x04F8FAFC)],
  );

  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0B1124),
      Color(0xFF111A32),
      Color(0xFF0B1124),
    ],
  );

  // ─── Legacy compat (shadows) ───
  static List<BoxShadow> glow(Color color, {double opacity = 0.5}) {
    return [
      BoxShadow(
        color: color.withAlpha((opacity * 50).round()),
        blurRadius: 16,
        spreadRadius: 2,
      ),
    ];
  }

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x50000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  // ─── Legacy compat (status helpers) ───
  static Color statusColor(String status) {
    return switch (status) {
      'Belum Dibaca' => statusUnread,
      'Sedang Dibaca' => statusReading,
      'Sudah Dibaca' => statusDone,
      _ => textSecondary,
    };
  }

  static IconData statusIcon(String status) {
    return switch (status) {
      'Belum Dibaca' => Icons.radio_button_unchecked_rounded,
      'Sedang Dibaca' => Icons.hourglass_top_rounded,
      'Sudah Dibaca' => Icons.check_circle_rounded,
      _ => Icons.help_outline_rounded,
    };
  }

  // ─── Legacy compat (snackbar helpers) ───
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
