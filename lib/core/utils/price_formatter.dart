import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class PriceFormatter {
  // Format price with currency symbol
  static String formatPrice(double price, {bool isArabic = false}) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    final formattedPrice = formatter.format(price);
    
    if (isArabic) {
      return '$formattedPrice ${AppConstants.currencySymbolAr}';
    } else {
      return '${AppConstants.currencySymbol} $formattedPrice';
    }
  }

  // Format price without currency symbol
  static String formatPriceWithoutCurrency(double price) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return formatter.format(price);
  }

  // Format price as integer (no decimals)
  static String formatPriceAsInt(double price, {bool isArabic = false}) {
    final formatter = NumberFormat('#,##0', 'en_US');
    final formattedPrice = formatter.format(price);
    
    if (isArabic) {
      return '$formattedPrice ${AppConstants.currencySymbolAr}';
    } else {
      return '${AppConstants.currencySymbol} $formattedPrice';
    }
  }

  // Calculate discount percentage
  static String formatDiscountPercentage(double originalPrice, double discountedPrice) {
    if (originalPrice <= 0 || discountedPrice >= originalPrice) {
      return '0%';
    }
    
    final discount = ((originalPrice - discountedPrice) / originalPrice * 100).round();
    return '$discount%';
  }

  // Calculate discount amount
  static double calculateDiscountAmount(double originalPrice, double discountedPrice) {
    if (discountedPrice >= originalPrice) {
      return 0;
    }
    return originalPrice - discountedPrice;
  }

  // Calculate total with tax
  static double calculateTotalWithTax(double subtotal, double taxPercentage) {
    return subtotal + (subtotal * taxPercentage / 100);
  }

  // Calculate tax amount
  static double calculateTaxAmount(double subtotal, double taxPercentage) {
    return subtotal * taxPercentage / 100;
  }

  // Parse price from string
  static double? parsePrice(String priceString) {
    // Remove currency symbols and commas
    final cleanString = priceString
        .replaceAll(AppConstants.currencySymbol, '')
        .replaceAll(AppConstants.currencySymbolAr, '')
        .replaceAll(',', '')
        .trim();
    
    return double.tryParse(cleanString);
  }

  // Format profit margin percentage
  static String formatProfitMargin(double costPrice, double sellingPrice) {
    if (costPrice <= 0 || sellingPrice <= costPrice) {
      return '0%';
    }
    
    final margin = ((sellingPrice - costPrice) / costPrice * 100);
    return '${margin.toStringAsFixed(1)}%';
  }

  // Calculate profit amount
  static double calculateProfit(double costPrice, double sellingPrice, int quantity) {
    if (sellingPrice <= costPrice) {
      return 0;
    }
    return (sellingPrice - costPrice) * quantity;
  }

  PriceFormatter._();
}
