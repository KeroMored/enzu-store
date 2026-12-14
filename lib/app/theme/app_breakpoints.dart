import 'package:flutter/material.dart';

/// Responsive breakpoints for the design system
class AppBreakpoints {
  // === Breakpoint Values ===
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
  static const double wide = 1600;

  // === Helper Methods ===
  
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobile;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobile && width < desktop;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktop;
  }

  static bool isWide(BuildContext context) {
    return MediaQuery.of(context).size.width >= wide;
  }

  /// Get number of columns for product grid based on screen size
  static int getProductGridColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= wide) return 4;
    if (width >= desktop) return 3;
    if (width >= tablet) return 2;
    return 1;
  }

  /// Get maximum content width for centered layouts
  static double getMaxContentWidth(BuildContext context) {
    return isWide(context) ? 1440 : double.infinity;
  }

  AppBreakpoints._();
}
