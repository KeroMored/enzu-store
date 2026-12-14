import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/game_attempts_model.dart';
import '../models/coupon_model.dart';
import '../../core/services/device_service.dart';
import 'coupon_repository.dart';

class GameRepository {
  final FirebaseFirestore _firestore;
  final DeviceService _deviceService;
  final CouponRepository _couponRepository;

  GameRepository({
    FirebaseFirestore? firestore,
    DeviceService? deviceService,
    CouponRepository? couponRepository,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _deviceService = deviceService ?? DeviceService(),
        _couponRepository = couponRepository ?? CouponRepository();

  /// Get today's date string (YYYY-MM-DD)
  String _getTodayDate() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  /// Get current user ID (null if guest)
  String? _getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  /// Check if can play today (checks both device AND user)
  Future<GameAttemptsModel> getTodayAttempts() async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final userId = _getCurrentUserId();
      final today = _getTodayDate();
      
      // Check device attempts
      final deviceDocId = '${deviceId}_$today';
      final deviceDoc = await _firestore.collection('game_attempts').doc(deviceDocId).get();
      
      GameAttemptsModel deviceAttempts;
      if (deviceDoc.exists) {
        deviceAttempts = GameAttemptsModel.fromFirestore(deviceDoc);
      } else {
        deviceAttempts = GameAttemptsModel(
          deviceId: deviceId,
          userId: userId,
          date: today,
          attemptsUsed: 0,
        );
      }
      
      // If user is logged in, also check user attempts
      if (userId != null) {
        final userDocId = '${userId}_$today';
        final userDoc = await _firestore.collection('game_attempts').doc(userDocId).get();
        
        if (userDoc.exists) {
          final userAttempts = GameAttemptsModel.fromFirestore(userDoc);
          
          // Return the more restrictive one (whoever played more)
          if (userAttempts.hasWon || deviceAttempts.hasWon) {
            // If either won, both can't play
            return deviceAttempts.copyWith(hasWon: true, attemptsUsed: 3);
          }
          
          // Return the one with more attempts used
          if (userAttempts.attemptsUsed >= deviceAttempts.attemptsUsed) {
            return userAttempts;
          }
        }
      }
      
      return deviceAttempts;
    } catch (e) {
      print('❌ Error getting game attempts: $e');
      final deviceId = await _deviceService.getDeviceId();
      return GameAttemptsModel(
        deviceId: deviceId,
        userId: _getCurrentUserId(),
        date: _getTodayDate(),
        attemptsUsed: 0,
      );
    }
  }

  /// Get reward for attempt number (RANDOM selection)
  CouponType _getRewardForAttempt(int attemptNumber) {
    // All rewards available for any attempt
    final allRewards = [
      CouponType.freeShipping,     // شحن مجاني
      CouponType.discount5Percent,  // خصم 5%
      CouponType.discount8Percent,  // خصم 8%
      CouponType.discount30Fixed,   // خصم 30ج
      CouponType.discount40Fixed,   // خصم 40ج
      CouponType.discount50Fixed,   // خصم 50ج
      CouponType.discount75Fixed,   // خصم 75ج (للطلبات فوق 1000ج)
    ];
    
    // Shuffle and pick random
    allRewards.shuffle();
    return allRewards.first;
  }
  
  /// Get coupon type from prize text - for matching game prizes to coupons
  CouponType? getCouponTypeFromPrize(String prizeText) {
    if (prizeText.contains('شحن مجاني') || prizeText.contains('🚚')) {
      return CouponType.freeShipping;
    } else if (prizeText.contains('خصم 5%') || prizeText.contains('📊')) {
      return CouponType.discount5Percent;
    } else if (prizeText.contains('خصم 8%') || prizeText.contains('📈')) {
      return CouponType.discount8Percent;
    } else if (prizeText.contains('خصم 30') || prizeText.contains('30ج')) {
      return CouponType.discount30Fixed;
    } else if (prizeText.contains('خصم 40') || prizeText.contains('40ج')) {
      return CouponType.discount40Fixed;
    } else if (prizeText.contains('خصم 50') || prizeText.contains('50ج')) {
      return CouponType.discount50Fixed;
    } else if (prizeText.contains('خصم 60') || prizeText.contains('60ج')) {
      return CouponType.discount60Fixed;
    } else if (prizeText.contains('خصم 75') || prizeText.contains('75ج')) {
      return CouponType.discount75Fixed;
    }
    return null; // No coupon for "Try Again" or "لا شيء"
  }
  
  /// Record game win with specific prize type
  Future<CouponModel?> recordWinWithPrize(String prizeText) async {
    final couponType = getCouponTypeFromPrize(prizeText);
    if (couponType == null) {
      print('⚠️ No coupon type for prize: $prizeText');
      return null;
    }
    
    try {
      final deviceId = await _deviceService.getDeviceId();
      final userId = _getCurrentUserId();
      final today = _getTodayDate();
      
      // Get current attempts
      final attempts = await getTodayAttempts();
      final attemptNumber = attempts.attemptsUsed + 1;
      
      // Create coupon with the specific type
      final coupon = await _couponRepository.createCoupon(
        type: couponType,
        source: CouponSource.game,
      );

      // Update device attempts
      final deviceDocId = '${deviceId}_$today';
      await _firestore.collection('game_attempts').doc(deviceDocId).set({
        'deviceId': deviceId,
        if (userId != null) 'userId': userId,
        'date': today,
        'attemptsUsed': FieldValue.increment(1),
        'couponsWon': FieldValue.arrayUnion([coupon.id]),
        'hasWon': true, // Mark as won
      }, SetOptions(merge: true));

      // If user is logged in, also update user attempts
      if (userId != null) {
        final userDocId = '${userId}_$today';
        await _firestore.collection('game_attempts').doc(userDocId).set({
          'deviceId': deviceId,
          'userId': userId,
          'date': today,
          'attemptsUsed': FieldValue.increment(1),
          'couponsWon': FieldValue.arrayUnion([coupon.id]),
          'hasWon': true, // Mark as won
        }, SetOptions(merge: true));
      }

      print('✅ Won ${coupon.description} on attempt $attemptNumber from prize: $prizeText');
      return coupon;
    } catch (e) {
      print('❌ Error recording win: $e');
      return null;
    }
  }

  /// Record game win and create coupon
  Future<CouponModel?> recordWin() async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final userId = _getCurrentUserId();
      final today = _getTodayDate();
      
      // Get current attempts
      final attempts = await getTodayAttempts();
      final attemptNumber = attempts.attemptsUsed + 1;
      
      // Create coupon
      final rewardType = _getRewardForAttempt(attemptNumber);
      final coupon = await _couponRepository.createCoupon(
        type: rewardType,
        source: CouponSource.game,
      );

      // Update device attempts
      final deviceDocId = '${deviceId}_$today';
      await _firestore.collection('game_attempts').doc(deviceDocId).set({
        'deviceId': deviceId,
        if (userId != null) 'userId': userId,
        'date': today,
        'attemptsUsed': FieldValue.increment(1),
        'couponsWon': FieldValue.arrayUnion([coupon.id]),
        'hasWon': true, // Mark as won
      }, SetOptions(merge: true));

      // If user is logged in, also update user attempts
      if (userId != null) {
        final userDocId = '${userId}_$today';
        await _firestore.collection('game_attempts').doc(userDocId).set({
          'deviceId': deviceId,
          'userId': userId,
          'date': today,
          'attemptsUsed': FieldValue.increment(1),
          'couponsWon': FieldValue.arrayUnion([coupon.id]),
          'hasWon': true, // Mark as won
        }, SetOptions(merge: true));
      }

      print('✅ Won ${coupon.description} on attempt $attemptNumber');
      return coupon;
    } catch (e) {
      print('❌ Error recording win: $e');
      return null;
    }
  }

  /// Record game loss (or draw)
  Future<void> recordLoss() async {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final userId = _getCurrentUserId();
      final today = _getTodayDate();
      
      // Update device attempts
      final deviceDocId = '${deviceId}_$today';
      await _firestore.collection('game_attempts').doc(deviceDocId).set({
        'deviceId': deviceId,
        if (userId != null) 'userId': userId,
        'date': today,
        'attemptsUsed': FieldValue.increment(1),
      }, SetOptions(merge: true));

      // If user is logged in, also update user attempts
      if (userId != null) {
        final userDocId = '${userId}_$today';
        await _firestore.collection('game_attempts').doc(userDocId).set({
          'deviceId': deviceId,
          'userId': userId,
          'date': today,
          'attemptsUsed': FieldValue.increment(1),
        }, SetOptions(merge: true));
      }

      print('✅ Recorded game loss/draw');
    } catch (e) {
      print('❌ Error recording loss: $e');
    }
  }

  /// Check if can play today
  Future<bool> canPlayToday() async {
    try {
      final attempts = await getTodayAttempts();
      return attempts.canPlay;
    } catch (e) {
      print('❌ Error checking can play: $e');
      return false;
    }
  }

  /// Get remaining attempts
  Future<int> getRemainingAttempts() async {
    try {
      final attempts = await getTodayAttempts();
      return attempts.remainingAttempts;
    } catch (e) {
      print('❌ Error getting remaining attempts: $e');
      return 0;
    }
  }

  /// Stream today's attempts
  Stream<GameAttemptsModel> watchTodayAttempts() async* {
    try {
      final deviceId = await _deviceService.getDeviceId();
      final today = _getTodayDate();
      final docId = '${deviceId}_$today';
      
      // First, ensure document exists
      await getTodayAttempts();
      
      yield* _firestore
          .collection('game_attempts')
          .doc(docId)
          .snapshots()
          .map((doc) {
        if (doc.exists && doc.data() != null) {
          return GameAttemptsModel.fromFirestore(doc);
        } else {
          // Return default for today
          return GameAttemptsModel(
            deviceId: deviceId,
            date: today,
            attemptsUsed: 0,
          );
        }
      });
    } catch (e) {
      print('❌ Error watching attempts: $e');
      // Return default stream on error
      final deviceId = await _deviceService.getDeviceId();
      yield GameAttemptsModel(
        deviceId: deviceId,
        date: _getTodayDate(),
        attemptsUsed: 0,
      );
    }
  }
}
