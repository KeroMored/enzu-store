import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class GameAttemptsModel extends Equatable {
  final String deviceId;
  final String? userId; // Can be null for guest users
  final String date; // YYYY-MM-DD format
  final int attemptsUsed; // 0-3
  final List<String> couponsWon; // IDs of coupons won today
  final bool hasWon; // Has won at least once today

  const GameAttemptsModel({
    required this.deviceId,
    this.userId,
    required this.date,
    required this.attemptsUsed,
    this.couponsWon = const [],
    this.hasWon = false,
  });

  // Get remaining attempts (minimum 0)
  int get remainingAttempts => (3 - attemptsUsed).clamp(0, 3);

  // Can play? (not won yet AND has attempts left)
  bool get canPlay => !hasWon && attemptsUsed < 3;

  // Get attempt difficulty
  int get currentAttemptNumber => attemptsUsed + 1;

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'deviceId': deviceId,
      if (userId != null) 'userId': userId,
      'date': date,
      'attemptsUsed': attemptsUsed,
      'couponsWon': couponsWon,
      'hasWon': hasWon,
    };
  }

  // Create from Firestore
  factory GameAttemptsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GameAttemptsModel(
      deviceId: data['deviceId'] as String,
      userId: data['userId'] as String?,
      date: data['date'] as String,
      attemptsUsed: data['attemptsUsed'] as int? ?? 0,
      couponsWon: List<String>.from(data['couponsWon'] ?? []),
      hasWon: data['hasWon'] as bool? ?? false,
    );
  }

  // Copy with
  GameAttemptsModel copyWith({
    String? deviceId,
    String? userId,
    String? date,
    int? attemptsUsed,
    List<String>? couponsWon,
    bool? hasWon,
  }) {
    return GameAttemptsModel(
      deviceId: deviceId ?? this.deviceId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      attemptsUsed: attemptsUsed ?? this.attemptsUsed,
      couponsWon: couponsWon ?? this.couponsWon,
      hasWon: hasWon ?? this.hasWon,
    );
  }

  @override
  List<Object?> get props => [deviceId, userId, date, attemptsUsed, couponsWon, hasWon];
}
