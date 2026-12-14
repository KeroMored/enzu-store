import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum AdminRole {
  superAdmin, // Full access
  admin, // Most access
  staff, // Limited access
}

class AdminUserModel extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final AdminRole role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const AdminUserModel({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    this.isActive = true,
    required this.createdAt,
    this.lastLoginAt,
  });

  // Check permissions
  bool get isSuperAdmin => role == AdminRole.superAdmin;
  bool get canManageProducts =>
      role == AdminRole.superAdmin || role == AdminRole.admin;
  bool get canManageOrders => true; // All admin users
  bool get canManageUsers => role == AdminRole.superAdmin;
  bool get canManageSettings => role == AdminRole.superAdmin;
  bool get canViewReports => true;

  // Create from Firestore
  factory AdminUserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return AdminUserModel(
      id: doc.id,
      email: data['email'] as String,
      displayName: data['displayName'] as String,
      role: AdminRole.values.firstWhere(
        (e) => e.name == data['role'],
        orElse: () => AdminRole.staff,
      ),
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastLoginAt: data['lastLoginAt'] != null
          ? (data['lastLoginAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role.name,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': lastLoginAt != null
          ? Timestamp.fromDate(lastLoginAt!)
          : null,
    };
  }

  // Copy with
  AdminUserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    AdminRole? role,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return AdminUserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    role,
    isActive,
    createdAt,
    lastLoginAt,
  ];
}
