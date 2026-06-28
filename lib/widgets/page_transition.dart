import 'package:flutter/material.dart';
import '../theme/app_curves.dart';

/// Premium push route with slide + fade + scale.
Route<T> premiumPush<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, anim, secondaryAnimation, child) {
      final curve = CurvedAnimation(parent: anim, curve: AppCurves.premiumSpring);
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(curve),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curve),
          child: child,
        ),
      );
    },
    transitionDuration: AppCurves.durationSlow,
  );
}

/// Premium fade-through replacement (e.g., login → main).
Route<T> premiumReplace<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, anim, secondaryAnimation, child) {
      return FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: anim, curve: AppCurves.glassFade),
        ),
        child: child,
      );
    },
    transitionDuration: AppCurves.durationSlow,
  );
}
