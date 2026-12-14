import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/loyalty_points_model.dart';
import '../models/coupon_model.dart';
import '../../core/services/device_service.dart';
import 'coupon_repository.dart';

class LoyaltyPointsRepository {
  final FirebaseFirestore _firestore;
  final DeviceService _deviceService;
  final CouponRepository _couponRepository;

  LoyaltyPointsRepository({
    FirebaseFirestore? firestore,
    DeviceService? deviceService,
    CouponRepository? couponRepository,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _deviceService = deviceService ?? DeviceService(),
        _couponRepository = couponRepository ?? CouponRepository();

  /// Calculate points from order amount (5%)
  int calculatePoints(double orderAmount) {
    return (orderAmount * 0.05).round();
  }

  /// Get or create loyalty points document
  Future<LoyaltyPointsModel> getOrCreateLoyaltyPoints() async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final docRef = _firestore.collection('loyalty_points').doc(deviceId);
      final doc = await docRef.get();

      if (doc.exists) {
        return LoyaltyPointsModel.fromFirestore(doc);
      }

      // Create new
      final newPoints = LoyaltyPointsModel(
        deviceId: deviceId,
        totalPoints: 0,
        availablePoints: 0,
        lastUpdated: DateTime.now(),
      );

      await docRef.set(newPoints.toFirestore());
      return newPoints;
    } catch (e) {
      print('❌ Error getting loyalty points: $e');
      rethrow;
    }
  }

  /// Add points after order is delivered
  Future<void> addPointsForOrder({
    required String orderId,
    required double orderAmount,
  }) async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final docRef = _firestore.collection('loyalty_points').doc(deviceId);
      
      final points = calculatePoints(orderAmount);
      final transaction = PointTransaction(
        orderId: orderId,
        points: points,
        orderAmount: orderAmount,
        earnedAt: DateTime.now(),
      );

      await _firestore.runTransaction((txn) async {
        final doc = await txn.get(docRef);
        
        LoyaltyPointsModel loyaltyPoints;
        if (doc.exists) {
          loyaltyPoints = LoyaltyPointsModel.fromFirestore(doc);
        } else {
          loyaltyPoints = LoyaltyPointsModel(
            deviceId: deviceId,
            totalPoints: 0,
            availablePoints: 0,
            lastUpdated: DateTime.now(),
            transactions: [],
          );
        }

        // Check if points already added for this order
        if (loyaltyPoints.transactions.any((t) => t.orderId == orderId)) {
          print('⚠️ Points already added for order $orderId');
          return;
        }

        // Add new transaction
        final updatedTransactions = [...loyaltyPoints.transactions, transaction];
        final updatedPoints = loyaltyPoints.copyWith(
          totalPoints: loyaltyPoints.totalPoints + points,
          availablePoints: loyaltyPoints.availablePoints + points,
          lastUpdated: DateTime.now(),
          transactions: updatedTransactions,
        );

        txn.set(docRef, updatedPoints.toFirestore());
      });

      print('✅ Added $points points for order $orderId');
    } catch (e) {
      print('❌ Error adding points: $e');
      rethrow;
    }
  }

  /// Remove points if order is returned
  Future<void> removePointsForOrder(String orderId) async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final docRef = _firestore.collection('loyalty_points').doc(deviceId);

      await _firestore.runTransaction((txn) async {
        final doc = await txn.get(docRef);
        if (!doc.exists) return;

        final loyaltyPoints = LoyaltyPointsModel.fromFirestore(doc);
        
        // Find transaction
        final transaction = loyaltyPoints.transactions
            .firstWhere((t) => t.orderId == orderId, orElse: () {
          throw Exception('Transaction not found');
        });

        // Remove transaction and subtract points
        final updatedTransactions = loyaltyPoints.transactions
            .where((t) => t.orderId != orderId)
            .toList();

        final updatedPoints = loyaltyPoints.copyWith(
          totalPoints: loyaltyPoints.totalPoints - transaction.points,
          availablePoints: loyaltyPoints.availablePoints - transaction.points,
          lastUpdated: DateTime.now(),
          transactions: updatedTransactions,
        );

        txn.set(docRef, updatedPoints.toFirestore());
      });

      print('✅ Removed points for returned order $orderId');
    } catch (e) {
      print('❌ Error removing points: $e');
      rethrow;
    }
  }

  /// Redeem 1000 points for a reward (RANDOM selection)
  Future<CouponModel?> redeemPoints() async {
    try {
      final loyaltyPoints = await getOrCreateLoyaltyPoints();

      if (!loyaltyPoints.canRedeem) {
        print('⚠️ Not enough points to redeem (need 1000, have ${loyaltyPoints.availablePoints})');
        return null;
      }

      // Randomly select reward type from ALL available rewards
      final allRewardTypes = [
        CouponType.freeShipping,     // شحن مجاني
        CouponType.discount5Percent,  // خصم 5%
        CouponType.discount8Percent,  // خصم 8%
        CouponType.discount30Fixed,   // خصم 30ج
        CouponType.discount50Fixed,   // خصم 50ج
      ];
      allRewardTypes.shuffle();
      final selectedType = allRewardTypes.first;

      // Create coupon
      final coupon = await _couponRepository.createCoupon(
        type: selectedType,
        source: CouponSource.loyaltyPoints,
      );

      // Deduct 1000 points
      final deviceId = await _deviceService.getDeviceId();
      final docRef = _firestore.collection('loyalty_points').doc(deviceId);

      await docRef.update({
        'availablePoints': FieldValue.increment(-1000),
        'lastUpdated': Timestamp.now(),
      });

      print('✅ Redeemed 1000 points for ${coupon.description}');
      return coupon;
    } catch (e) {
      print('❌ Error redeeming points: $e');
      return null;
    }
  }

  /// Stream loyalty points
  Stream<LoyaltyPointsModel> watchLoyaltyPoints() async* {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final docRef = _firestore.collection('loyalty_points').doc(deviceId);

      yield* docRef.snapshots().map((doc) {
        if (doc.exists) {
          return LoyaltyPointsModel.fromFirestore(doc);
        } else {
          return LoyaltyPointsModel(
            deviceId: deviceId,
            totalPoints: 0,
            availablePoints: 0,
            lastUpdated: DateTime.now(),
          );
        }
      });
    } catch (e) {
      print('❌ Error watching loyalty points: $e');
      rethrow;
    }
  }
}
