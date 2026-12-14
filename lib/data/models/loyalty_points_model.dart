import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class LoyaltyPointsModel extends Equatable {
  final String deviceId;
  final int totalPoints;
  final int availablePoints; // النقاط المتاحة (بعد خصم المستخدمة)
  final DateTime lastUpdated;
  final List<PointTransaction> transactions;

  const LoyaltyPointsModel({
    required this.deviceId,
    required this.totalPoints,
    required this.availablePoints,
    required this.lastUpdated,
    this.transactions = const [],
  });

  // Can redeem reward (1000 points)?
  bool get canRedeem => availablePoints >= 1000;

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'deviceId': deviceId,
      'totalPoints': totalPoints,
      'availablePoints': availablePoints,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'transactions': transactions.map((t) => t.toMap()).toList(),
    };
  }

  // Create from Firestore
  factory LoyaltyPointsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LoyaltyPointsModel(
      deviceId: data['deviceId'] as String,
      totalPoints: data['totalPoints'] as int? ?? 0,
      availablePoints: data['availablePoints'] as int? ?? 0,
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
      transactions: (data['transactions'] as List<dynamic>?)
              ?.map((t) => PointTransaction.fromMap(t as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  // Copy with
  LoyaltyPointsModel copyWith({
    String? deviceId,
    int? totalPoints,
    int? availablePoints,
    DateTime? lastUpdated,
    List<PointTransaction>? transactions,
  }) {
    return LoyaltyPointsModel(
      deviceId: deviceId ?? this.deviceId,
      totalPoints: totalPoints ?? this.totalPoints,
      availablePoints: availablePoints ?? this.availablePoints,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      transactions: transactions ?? this.transactions,
    );
  }

  @override
  List<Object?> get props => [
        deviceId,
        totalPoints,
        availablePoints,
        lastUpdated,
        transactions,
      ];
}

// Point Transaction
class PointTransaction extends Equatable {
  final String orderId;
  final int points;
  final double orderAmount;
  final DateTime earnedAt;
  final bool isRedeemed; // هل النقاط دي اتخصمت (استخدمت)؟

  const PointTransaction({
    required this.orderId,
    required this.points,
    required this.orderAmount,
    required this.earnedAt,
    this.isRedeemed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'points': points,
      'orderAmount': orderAmount,
      'earnedAt': Timestamp.fromDate(earnedAt),
      'isRedeemed': isRedeemed,
    };
  }

  factory PointTransaction.fromMap(Map<String, dynamic> map) {
    return PointTransaction(
      orderId: map['orderId'] as String,
      points: map['points'] as int,
      orderAmount: (map['orderAmount'] as num).toDouble(),
      earnedAt: (map['earnedAt'] as Timestamp).toDate(),
      isRedeemed: map['isRedeemed'] as bool? ?? false,
    );
  }

  PointTransaction copyWith({
    String? orderId,
    int? points,
    double? orderAmount,
    DateTime? earnedAt,
    bool? isRedeemed,
  }) {
    return PointTransaction(
      orderId: orderId ?? this.orderId,
      points: points ?? this.points,
      orderAmount: orderAmount ?? this.orderAmount,
      earnedAt: earnedAt ?? this.earnedAt,
      isRedeemed: isRedeemed ?? this.isRedeemed,
    );
  }

  @override
  List<Object?> get props => [orderId, points, orderAmount, earnedAt, isRedeemed];
}
