import 'package:flutter/material.dart';

class AppCurves {
  AppCurves._();

  /// Ultra-smooth premium deceleration
  static const Cubic premiumDecelerate = Cubic(0.16, 1.0, 0.3, 1.0);

  /// Subtle bounce for micro-interactions
  static const Cubic premiumSpring = Cubic(0.34, 1.56, 0.64, 1.0);

  /// Smooth ease-out for entrances
  static const Cubic premiumEaseOut = Cubic(0.16, 1.0, 0.3, 1.0);

  /// Smooth ease-in for exits
  static const Cubic premiumEaseIn = Cubic(0.4, 0.0, 0.6, 1.0);

  /// Glass-morphism fade
  static const Cubic glassFade = Cubic(0.2, 0.0, 0.4, 1.0);

  // Durations
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationNormal = Duration(milliseconds: 350);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationPage = Duration(milliseconds: 400);
  static const Duration durationSplash = Duration(milliseconds: 1800);
}

extension CurveExtension on Curve {
  Animatable<double> get animatable => CurveTween(curve: this);
}
