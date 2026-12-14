import 'package:flutter/animation.dart';

/// Premium Motion Design System
/// Defines consistent animation durations, curves, and values across the application
class MotionConstants {
  MotionConstants._();

  // Durations
  static const Duration durationInstant = Duration(milliseconds: 100);
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationStandard = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 400);
  static const Duration durationExtraSlow = Duration(milliseconds: 600);

  // Easing Curves
  static const Curve curveEaseOut = Curves.easeOut;
  static const Curve curveEaseIn = Curves.easeIn;
  static const Curve curveEaseInOut = Curves.easeInOut;
  static const Curve curveEaseOutBack = Curves.easeOutBack;
  static const Curve curveEaseOutCubic = Curves.easeOutCubic;
  static const Curve curveEaseInOutCubic = Curves.easeInOutCubic;
  static const Curve curveDecelerate = Curves.decelerate;

  // Slide Distances
  static const double slideDistanceSmall = 16.0;
  static const double slideDistanceMedium = 32.0;
  static const double slideDistanceLarge = 48.0;

  // Scale Values
  static const double scaleHoverSmall = 1.02;
  static const double scaleHoverMedium = 1.05;
  static const double scalePressSmall = 0.98;
  static const double scalePressMedium = 0.95;

  // Stagger
  static const Duration staggerShort = Duration(milliseconds: 50);
  static const Duration staggerMedium = Duration(milliseconds: 100);
  static const Duration staggerLong = Duration(milliseconds: 150);

  // Floating Button
  static const Duration floatCycleDuration = Duration(seconds: 3);
  static const Duration pulseDuration = Duration(seconds: 2);
  static const double floatAmplitude = 8.0;
  static const double pulseScale = 1.1;

  // Elevation
  static const double elevationHoverSmall = 4.0;
  static const double elevationHoverMedium = 8.0;
  static const double elevationHoverLarge = 12.0;

  // Opacity
  static const double opacityDisabled = 0.38;
  static const double opacitySubtle = 0.6;
  static const double opacityMedium = 0.8;

  // Page Transitions
  static const Duration pageTransitionDuration = Duration(milliseconds: 250);
  static const Curve pageTransitionCurve = curveEaseInOutCubic;

  // Scroll Reveal
  static const double scrollRevealOffset = 60.0;
  static const Duration scrollRevealDuration = durationStandard;
  static const Curve scrollRevealCurve = curveEaseOutCubic;
}
