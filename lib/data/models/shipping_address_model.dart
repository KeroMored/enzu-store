import 'package:equatable/equatable.dart';

class ShippingAddressModel extends Equatable {
  final String fullName;
  final String phoneNumber;
  final String? secondaryPhone;
  final String governorate;
  final String cityOrArea;
  final String detailedAddress;
  final String? deliveryInstructions;
  final String countryCode; // For future expansion (default: 'EG')

  const ShippingAddressModel({
    required this.fullName,
    required this.phoneNumber,
    this.secondaryPhone,
    required this.governorate,
    required this.cityOrArea,
    required this.detailedAddress,
    this.deliveryInstructions,
    this.countryCode = 'EG',
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'secondaryPhone': secondaryPhone,
      'governorate': governorate,
      'cityOrArea': cityOrArea,
      'detailedAddress': detailedAddress,
      'deliveryInstructions': deliveryInstructions,
      'countryCode': countryCode,
    };
  }

  // Create from JSON
  factory ShippingAddressModel.fromJson(Map<String, dynamic> json) {
    return ShippingAddressModel(
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      secondaryPhone: json['secondaryPhone'] as String?,
      governorate: json['governorate'] as String,
      cityOrArea: json['cityOrArea'] as String,
      detailedAddress: json['detailedAddress'] as String,
      deliveryInstructions: json['deliveryInstructions'] as String?,
      countryCode: json['countryCode'] as String? ?? 'EG',
    );
  }

  // Copy with method
  ShippingAddressModel copyWith({
    String? fullName,
    String? phoneNumber,
    String? secondaryPhone,
    String? governorate,
    String? cityOrArea,
    String? detailedAddress,
    String? deliveryInstructions,
    String? countryCode,
  }) {
    return ShippingAddressModel(
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      secondaryPhone: secondaryPhone ?? this.secondaryPhone,
      governorate: governorate ?? this.governorate,
      cityOrArea: cityOrArea ?? this.cityOrArea,
      detailedAddress: detailedAddress ?? this.detailedAddress,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      countryCode: countryCode ?? this.countryCode,
    );
  }

  // Formatted phone for display
  String get formattedPhone {
    // Egyptian phone format: +20 1XX XXX XXXX
    if (countryCode == 'EG' && phoneNumber.length == 11) {
      return '+20 ${phoneNumber.substring(0, 3)} ${phoneNumber.substring(3, 6)} ${phoneNumber.substring(6)}';
    }
    return phoneNumber;
  }

  // Full address string
  String get fullAddress {
    return '$detailedAddress, $cityOrArea, $governorate';
  }

  @override
  List<Object?> get props => [
    fullName,
    phoneNumber,
    secondaryPhone,
    governorate,
    cityOrArea,
    detailedAddress,
    deliveryInstructions,
    countryCode,
  ];
}
