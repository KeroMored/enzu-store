import '../../data/repositories/shipping_repository.dart';

/// Utility function to initialize default shipping zones
/// Call this once from admin panel or on first app launch
Future<void> initializeDefaultShippingZones() async {
  final shippingRepo = ShippingRepository();
  
  try {
    await shippingRepo.initializeDefaultZones();
    print('✅ Default shipping zones initialized successfully');
  } catch (e) {
    print('❌ Error initializing shipping zones: $e');
    rethrow;
  }
}
