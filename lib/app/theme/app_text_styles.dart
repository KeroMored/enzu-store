import 'package:flutter/material.dart';
import 'app_colors.dart';

/// ENZU Typography System based on Design Tokens
/// Arabic: Tajawal | English/Numbers: Plus Jakarta Sans
class AppTextStyles {
  // Font families
  static const String fontArabic = 'Tajawal';
  static const String fontEnglish = 'PlusJakartaSans';
  static const String fontDisplay = 'PlayfairDisplay';

  // === Hero Display / العناوين الكبرى ===
  // Usage: Hero sections, main landing headlines
  // Size: 36px - 48px | Weight: 800 (Extra Bold)
  
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontArabic,
    fontSize: 48,
    fontWeight: FontWeight.w800, // Extra Bold
    letterSpacing: -0.5,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontArabic,
    fontSize: 40,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.25,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontArabic,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  // === Section Headings / عناوين الأقسام ===
  // Usage: Section titles like "مقتنيات كوالا الفاخرة"
  // Size: 24px - 30px | Weight: 700 (Bold)
  
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontArabic,
    fontSize: 30,
    fontWeight: FontWeight.w700, // Bold
    letterSpacing: 0,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontArabic,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontArabic,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  // === Card Titles / عناوين المنتجات ===
  // Usage: Product names in cards
  // Size: 16px - 18px | Weight: 600 (Semi Bold)
  
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontArabic,
    fontSize: 18,
    fontWeight: FontWeight.w600, // Semi Bold
    letterSpacing: 0,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontArabic,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontArabic,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.45,
    color: AppColors.textPrimary,
  );

  // === Price / الأسعار ===
  // Usage: Product prices
  // Size: 18px - 22px | Weight: 700 (Bold)
  
  static const TextStyle priceLarge = TextStyle(
    fontFamily: fontEnglish,
    fontSize: 22,
    fontWeight: FontWeight.w700, // Bold
    letterSpacing: 0,
    height: 1.2,
    color: AppColors.primaryAccent,
  );

  static const TextStyle priceMedium = TextStyle(
    fontFamily: fontEnglish,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.3,
    color: AppColors.primaryAccent,
  );

  static const TextStyle priceSmall = TextStyle(
    fontFamily: fontEnglish,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.4,
    color: AppColors.primaryAccent,
  );

  /// Sale price in red
  static const TextStyle priceSale = TextStyle(
    fontFamily: fontEnglish,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.3,
    color: AppColors.saleBadge,
  );

  /// Original price strikethrough
  static const TextStyle priceOriginal = TextStyle(
    fontFamily: fontEnglish,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
    color: AppColors.textSecondary,
    decoration: TextDecoration.lineThrough,
  );

  // === Primary Buttons / أزرار الإجراء ===
  // Usage: Add to Cart, Checkout buttons
  // Size: 14px - 16px | Weight: 600 (Semi Bold)
  
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: fontArabic,
    fontSize: 16,
    fontWeight: FontWeight.w600, // Semi Bold
    letterSpacing: 0.4,
    height: 1,
    color: AppColors.textOnDark,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontFamily: fontArabic,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    height: 1,
    color: AppColors.textOnDark,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontFamily: fontArabic,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    height: 1,
    color: AppColors.textOnDark,
  );

  // === Body Text / نصوص الوصف والفقرات ===
  // Usage: Descriptions, paragraphs
  // Size: 14px - 15px | Weight: 400 (Regular)
  
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontArabic,
    fontSize: 15,
    fontWeight: FontWeight.w400, // Regular
    letterSpacing: 0.25,
    height: 1.6,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontArabic,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontArabic,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  // === Form Labels / عناوين حقول الإدخال ===
  // Usage: Input field labels
  // Size: 13px - 14px | Weight: 600 (Semi Bold)
  
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontArabic,
    fontSize: 14,
    fontWeight: FontWeight.w600, // Semi Bold
    letterSpacing: 0.15,
    height: 1,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontArabic,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontArabic,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1,
    color: AppColors.textSecondary,
  );

  // === Badges & Overlines / الوسوم والشارّات ===
  // Usage: HOT DROP, ضمان مدى الحياة, status badges
  // Size: 11px - 12px | Weight: 600 - 700
  
  static const TextStyle badge = TextStyle(
    fontFamily: fontArabic,
    fontSize: 11,
    fontWeight: FontWeight.w700, // Bold for emphasis
    letterSpacing: 0.5,
    height: 1,
    color: AppColors.textOnDark,
  );

  static const TextStyle overline = TextStyle(
    fontFamily: fontArabic,
    fontSize: 11,
    fontWeight: FontWeight.w600, // Semi Bold
    letterSpacing: 1.2,
    height: 1.6,
    color: AppColors.textSecondary,
  );

  // === Link Text ===
  
  static const TextStyle link = TextStyle(
    fontFamily: fontArabic,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.15,
    height: 1.5,
    color: AppColors.primaryAccent,
    decoration: TextDecoration.underline,
  );

  static const TextStyle linkSmall = TextStyle(
    fontFamily: fontArabic,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.15,
    height: 1.45,
    color: AppColors.primaryAccent,
    decoration: TextDecoration.underline,
  );

  // === Caption ===
  
  static const TextStyle caption = TextStyle(
    fontFamily: fontArabic,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.35,
    color: AppColors.textSecondary,
  );

  AppTextStyles._();
}
