import '../constants/app_constants.dart';

class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }
    
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    
    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Phone validation
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    // Egyptian phone number: 11 digits starting with 01
    final phoneRegex = RegExp(r'^01[0-2,5]{1}[0-9]{8}$');
    
    if (!phoneRegex.hasMatch(value)) {
      return 'Enter a valid Egyptian phone number';
    }
    
    return null;
  }

  // Product name validation
  static String? validateProductName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Product name is required';
    }
    
    if (value.length < AppConstants.minProductNameLength) {
      return 'Product name must be at least ${AppConstants.minProductNameLength} characters';
    }
    
    if (value.length > AppConstants.maxProductNameLength) {
      return 'Product name must not exceed ${AppConstants.maxProductNameLength} characters';
    }
    
    return null;
  }

  // Price validation
  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) {
      return 'Price is required';
    }
    
    final price = double.tryParse(value);
    
    if (price == null) {
      return 'Enter a valid price';
    }
    
    if (price <= 0) {
      return 'Price must be greater than zero';
    }
    
    return null;
  }

  // Stock validation
  static String? validateStock(String? value) {
    if (value == null || value.isEmpty) {
      return 'Stock quantity is required';
    }
    
    final stock = int.tryParse(value);
    
    if (stock == null) {
      return 'Enter a valid quantity';
    }
    
    if (stock < 0) {
      return 'Stock cannot be negative';
    }
    
    return null;
  }

  // Match validation (for password confirmation)
  static String? validateMatch(String? value, String? matchValue, {String fieldName = 'Password'}) {
    if (value != matchValue) {
      return '$fieldName does not match';
    }
    return null;
  }

  // URL validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }
    
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );
    
    if (!urlRegex.hasMatch(value)) {
      return 'Enter a valid URL';
    }
    
    return null;
  }

  Validators._();
}
