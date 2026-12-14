import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/coupon_model.dart';
import '../../core/services/device_service.dart';

class CouponRepository {
  final FirebaseFirestore _firestore;
  final DeviceService _deviceService;

  CouponRepository({
    FirebaseFirestore? firestore,
    DeviceService? deviceService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _deviceService = deviceService ?? DeviceService();

  /// Generate coupon code
  String _generateCouponCode() {
    final uuid = const Uuid().v4().split('-').first.toUpperCase();
    return 'ENZU-$uuid';
  }

  /// Create new coupon (3 hours validity)
  Future<CouponModel> createCoupon({
    required CouponType type,
    required CouponSource source,
  }) async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final now = DateTime.now();
      final expiryAt = now.add(const Duration(minutes: 30)); // 30 دقيقة (نصف ساعة)

      final coupon = CouponModel(
        id: '', // Will be set by Firestore
        code: _generateCouponCode(),
        type: type,
        source: source,
        deviceId: deviceId,
        createdAt: now,
        expiryAt: expiryAt,
      );

      final docRef = await _firestore
          .collection('coupons')
          .add(coupon.toFirestore());

      return coupon.copyWith(id: docRef.id);
    } catch (e) {
      print('❌ Error creating coupon: $e');
      rethrow;
    }
  }

  /// Get coupon by code
  Future<CouponModel?> getCouponByCode(String code) async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      
      final snapshot = await _firestore
          .collection('coupons')
          .where('code', isEqualTo: code)
          .where('deviceId', isEqualTo: deviceId) // Must match device
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      final coupon = CouponModel.fromFirestore(snapshot.docs.first);
      
      // ✨ Check if already used or expired
      if (coupon.isUsed) {
        print('⚠️ Coupon already used');
        return null; // Return null for used coupons
      }
      
      if (coupon.expiryAt.isBefore(DateTime.now())) {
        print('⚠️ Coupon expired');
        return null; // Return null for expired coupons
      }

      return coupon;
    } catch (e) {
      print('❌ Error getting coupon: $e');
      return null;
    }
  }

  /// Validate and use coupon
  Future<bool> useCoupon(String couponId, String orderId) async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      
      final docRef = _firestore.collection('coupons').doc(couponId);
      final doc = await docRef.get();

      if (!doc.exists) return false;

      final coupon = CouponModel.fromFirestore(doc);

      // Check if valid
      if (!coupon.isValid) return false;
      
      // Check device match
      if (coupon.deviceId != deviceId) return false;

      // Mark as used
      await docRef.update({
        'isUsed': true,
        'usedInOrderId': orderId,
        'usedAt': Timestamp.now(),
      });

      return true;
    } catch (e) {
      print('❌ Error using coupon: $e');
      return false;
    }
  }

  /// Get user's active coupons
  Future<List<CouponModel>> getActiveCoupons() async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final now = DateTime.now();

      final snapshot = await _firestore
          .collection('coupons')
          .where('deviceId', isEqualTo: deviceId)
          .where('isUsed', isEqualTo: false)
          .where('expiryAt', isGreaterThan: Timestamp.fromDate(now))
          .orderBy('expiryAt', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => CouponModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting active coupons: $e');
      return [];
    }
  }

  /// Delete expired coupons (cleanup)
  Future<void> cleanupExpiredCoupons() async {
    try {
      final now = DateTime.now();
      
      final snapshot = await _firestore
          .collection('coupons')
          .where('expiryAt', isLessThan: Timestamp.fromDate(now))
          .where('isUsed', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('✅ Cleaned up ${snapshot.docs.length} expired coupons');
    } catch (e) {
      print('❌ Error cleaning up coupons: $e');
    }
  }
}
