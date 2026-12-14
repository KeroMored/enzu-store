import 'package:equatable/equatable.dart';

class ShippingConfigModel extends Equatable {
  final double defaultFee;
  final Map<String, double> governorateFees; // Governorate-specific fees
  final double? freeShippingThreshold; // Minimum order for free shipping
  final bool freeShippingEnabled;

  const ShippingConfigModel({
    required this.defaultFee,
    this.governorateFees = const {},
    this.freeShippingThreshold,
    this.freeShippingEnabled = false,
  });

  // Default configuration
  factory ShippingConfigModel.defaultConfig() {
    return const ShippingConfigModel(
      defaultFee: 50.0, // Default 50 EGP
      governorateFees: {
        'القاهرة': 30.0,
        'الجيزة': 30.0,
        'الإسكندرية': 50.0,
        'الغربية': 60.0,
        'الدقهلية': 60.0,
        'أسيوط': 80.0,
        'سوهاج': 80.0,
      },
      freeShippingThreshold: 500.0,
      freeShippingEnabled: true,
    );
  }

  // Calculate shipping fee for an order
  double calculateFee(String governorate, double orderSubtotal) {
    // Check free shipping threshold
    if (freeShippingEnabled &&
        freeShippingThreshold != null &&
        orderSubtotal >= freeShippingThreshold!) {
      return 0.0;
    }

    // Get governorate-specific fee or default
    return governorateFees[governorate] ?? defaultFee;
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'defaultFee': defaultFee,
      'governorateFees': governorateFees,
      'freeShippingThreshold': freeShippingThreshold,
      'freeShippingEnabled': freeShippingEnabled,
    };
  }

  // Create from JSON
  factory ShippingConfigModel.fromJson(Map<String, dynamic> json) {
    return ShippingConfigModel(
      defaultFee: (json['defaultFee'] as num).toDouble(),
      governorateFees:
          (json['governorateFees'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, (value as num).toDouble()),
          ) ??
          {},
      freeShippingThreshold: json['freeShippingThreshold'] != null
          ? (json['freeShippingThreshold'] as num).toDouble()
          : null,
      freeShippingEnabled: json['freeShippingEnabled'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    defaultFee,
    governorateFees,
    freeShippingThreshold,
    freeShippingEnabled,
  ];
}
