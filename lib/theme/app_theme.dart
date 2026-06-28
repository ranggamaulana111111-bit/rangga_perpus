import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_sizes.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark();
    final textTheme = GoogleFonts.spaceGroteskTextTheme(base.textTheme);

    // ── Core Palette ──────────────────────────────────────
    // primary  = Crisp Silver‑White — dominant UI color (text, icons, buttons)
    // secondary = Electric Cyber Teal — sparingly (active/premium indicators)
    // tertiary  = Laser Cyan — sparingly (focus rings, glows, progress)
    final cs = ColorScheme.dark(
      primary: AppColors.textPrimary,
      onPrimary: AppColors.bgDark,
      secondary: AppColors.teal,
      onSecondary: AppColors.bgDark,
      tertiary: AppColors.cyan,
      onTertiary: AppColors.bgDark,
      surface: AppColors.bgSurface,
      onSurface: AppColors.textPrimary,
      error: AppColors.error,
      onError: Colors.white,
      outline: AppColors.glassBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.bgDark,

      // ── Typography (Space Grotesk) ───────────────────────
      textTheme: textTheme.apply(
        bodyColor: cs.onSurface,
        displayColor: cs.onSurface,
      ),

      // ── AppBar ───────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: cs.onSurface,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.0,
        ),
        iconTheme: IconThemeData(color: cs.onSurface),
      ),

      // ── Card ─────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: cs.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          side: BorderSide(color: cs.outline),
        ),
      ),

      // ── Bottom Nav ───────────────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: cs.secondary,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: GoogleFonts.spaceGrotesk(
          fontWeight: FontWeight.w600,
          fontSize: 10,
          letterSpacing: 1.0,
        ),
        unselectedLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),

      // ── Input ────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.glassBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: cs.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: cs.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: cs.tertiary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: cs.error),
        ),
        hintStyle: GoogleFonts.spaceGrotesk(
          color: AppColors.textMuted,
          fontSize: 13,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.inputPaddingH,
          vertical: AppSizes.inputPaddingV,
        ),
      ),

      // ── Elevated Button ──────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation: 0,
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.space2xl,
            vertical: AppSizes.spaceLg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            letterSpacing: 1.5,
          ),
        ),
      ),

      // ── Outlined Button ──────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 1.0,
          ),
        ),
      ),

      // ── Text Button ──────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.tertiary,
          textStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),

      // ── Dialog ───────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          side: BorderSide(color: cs.outline),
        ),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: cs.onSurface,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
      ),

      // ── Snackbar ─────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        contentTextStyle: GoogleFonts.spaceGrotesk(fontSize: 13),
      ),

      // ── Divider ──────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: cs.outline,
        thickness: 1,
      ),

      // ── Chip ─────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.glassBg,
        disabledColor: AppColors.bgSurfaceLight,
        selectedColor: cs.tertiary,
        secondarySelectedColor: AppColors.cyan,
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.spaceMd,
          vertical: AppSizes.spaceXs,
        ),
        labelStyle: GoogleFonts.spaceGrotesk(fontSize: 11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          side: BorderSide(color: cs.outline),
        ),
      ),

      // ── Progress Indicator ───────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: cs.tertiary,
        linearTrackColor: AppColors.glassBg,
      ),

      // ── Page Transitions ─────────────────────────────────
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _PremiumTransitionBuilder(),
          TargetPlatform.iOS: _PremiumTransitionBuilder(),
          TargetPlatform.windows: _PremiumTransitionBuilder(),
          TargetPlatform.linux: _PremiumTransitionBuilder(),
          TargetPlatform.macOS: _PremiumTransitionBuilder(),
        },
      ),
    );
  }
}

/// Premium page transition — slide + fade with cubic bezier.
class _PremiumTransitionBuilder extends PageTransitionsBuilder {
  const _PremiumTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curve = const Cubic(0.16, 1.0, 0.3, 1.0);
    final anim = CurvedAnimation(parent: animation, curve: curve);

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).animate(anim),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(anim),
        child: child,
      ),
    );
  }
}
