/// Consistent spacing scale for the design system
/// Based on 4px base unit for visual rhythm
class AppSpacing {
  // === Base Unit ===
  static const double baseUnit = 4.0;

  // === Spacing Scale ===
  static const double xxs = baseUnit * 1; // 4px
  static const double xs = baseUnit * 2; // 8px
  static const double sm = baseUnit * 3; // 12px
  static const double md = baseUnit * 4; // 16px
  static const double lg = baseUnit * 6; // 24px
  static const double xl = baseUnit * 8; // 32px
  static const double xxl = baseUnit * 12; // 48px
  static const double xxxl = baseUnit * 16; // 64px

  // === Component Specific ===
  
  /// Padding inside buttons
  static const double buttonPaddingVertical = md;
  static const double buttonPaddingHorizontal = lg;
  
  /// Padding inside cards
  static const double cardPadding = lg;
  static const double cardPaddingSmall = md;
  
  /// Page margins
  static const double pagePaddingMobile = md;
  static const double pagePaddingTablet = lg;
  static const double pagePaddingDesktop = xl;
  
  /// Section spacing
  static const double sectionSpacing = xxxl;
  static const double sectionSpacingSmall = xxl;
  
  /// Grid gaps
  static const double gridGapSmall = md;
  static const double gridGapMedium = lg;
  static const double gridGapLarge = xl;
  
  /// Form field spacing
  static const double formFieldGap = md;
  static const double formSectionGap = xl;

  AppSpacing._();
}
