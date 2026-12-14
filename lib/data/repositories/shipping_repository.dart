import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shipping_zone_model.dart';

class ShippingRepository {
  final FirebaseFirestore _firestore;
  static const String _collection = 'shipping_zones';

  ShippingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get all shipping zones
  Future<List<ShippingZoneModel>> getAllZones() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .get();

      final zones = snapshot.docs
          .map((doc) => ShippingZoneModel.fromJson(doc.data()))
          .toList();
      
      // Sort by shipping fee in memory
      zones.sort((a, b) => a.shippingFee.compareTo(b.shippingFee));
      
      return zones;
    } catch (e) {
      print('Error getting shipping zones: $e');
      return [];
    }
  }

  /// Get active shipping zones only
  Future<List<ShippingZoneModel>> getActiveZones() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .get();

      final zones = snapshot.docs
          .map((doc) => ShippingZoneModel.fromJson(doc.data()))
          .toList();
      
      // Sort by shipping fee in memory
      zones.sort((a, b) => a.shippingFee.compareTo(b.shippingFee));
      
      return zones;
    } catch (e) {
      print('Error getting active shipping zones: $e');
      return [];
    }
  }

  /// Get shipping fee for a specific governorate
  Future<double> getShippingFee(String governorate) async {
    try {
      print('🔍 Getting shipping fee for governorate: $governorate');
      final zones = await getActiveZones();
      
      print('📦 Found ${zones.length} active zones in Firebase');
      for (var zone in zones) {
        print('   Zone: ${zone.zoneName} - Fee: ${zone.shippingFee} - Governorates: ${zone.governorates.join(", ")}');
      }
      
      if (zones.isEmpty) {
        print('⚠️ Warning: No shipping zones found in Firebase');
        return 50.0; // Default fee if no zones configured
      }
      
      final fee = EgyptGovernorates.getShippingFee(governorate, zones);
      print('💰 Final shipping fee for $governorate: $fee');
      return fee;
    } catch (e) {
      print('❌ Error getting shipping fee: $e');
      return 50.0; // Default fee
    }
  }

  /// Create or update a shipping zone
  Future<void> saveZone(ShippingZoneModel zone) async {
    try {
      await _firestore.collection(_collection).doc(zone.id).set(zone.toJson());
    } catch (e) {
      print('Error saving shipping zone: $e');
      throw Exception('فشل حفظ منطقة الشحن');
    }
  }

  /// Delete a shipping zone
  Future<void> deleteZone(String zoneId) async {
    try {
      await _firestore.collection(_collection).doc(zoneId).delete();
    } catch (e) {
      print('Error deleting shipping zone: $e');
      throw Exception('فشل حذف منطقة الشحن');
    }
  }

  /// Initialize default shipping zones
  Future<void> initializeDefaultZones() async {
    try {
      // Check if zones already exist
      final snapshot = await _firestore.collection(_collection).limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        return; // Zones already exist
      }

      // Create default zones
      final defaultZones = _getDefaultZones();
      for (var zone in defaultZones) {
        await saveZone(zone);
      }
    } catch (e) {
      print('Error initializing default zones: $e');
    }
  }

  /// Get default shipping zones
  List<ShippingZoneModel> _getDefaultZones() {
    final now = DateTime.now();
    return [
      // Zone 1: Close governorates - 35 EGP
      ShippingZoneModel(
        id: 'zone_1_close',
        zoneName: 'محافظات قريبة',
        governorates: const [
          'المنيا',
          'بني سويف',
          'الفيوم',
        ],
        shippingFee: 35.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),

      // Zone 2: Central governorates - 50 EGP
      ShippingZoneModel(
        id: 'zone_2_central',
        zoneName: 'محافظات وسطى',
        governorates: const [
          'القاهرة',
          'الجيزة',
          'القليوبية',
          'أسيوط',
          'سوهاج',
        ],
        shippingFee: 50.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),

      // Zone 3: Far governorates - 65 EGP
      ShippingZoneModel(
        id: 'zone_3_far',
        zoneName: 'محافظات بعيدة',
        governorates: const [
          'الإسكندرية',
          'الغربية',
          'المنوفية',
          'الدقهلية',
          'الشرقية',
          'دمياط',
          'كفر الشيخ',
          'البحيرة',
          'قنا',
          'الأقصر',
          'أسوان',
        ],
        shippingFee: 65.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),

      // Zone 4: Remote governorates - 80 EGP
      ShippingZoneModel(
        id: 'zone_4_remote',
        zoneName: 'محافظات نائية',
        governorates: const [
          'البحر الأحمر',
          'الإسماعيلية',
          'السويس',
          'بورسعيد',
          'شمال سيناء',
          'جنوب سيناء',
          'مطروح',
          'الوادي الجديد',
        ],
        shippingFee: 80.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  /// Stream of shipping zones (for real-time updates)
  Stream<List<ShippingZoneModel>> watchZones() {
    return _firestore
        .collection(_collection)
        .orderBy('shippingFee')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShippingZoneModel.fromJson(doc.data()))
            .toList());
  }
}
