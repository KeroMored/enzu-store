import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum ExpenseCategory {
  advertising, // إعلانات
  packaging, // تغليف
  shipping, // شحن
  salaries, // رواتب
  rent, // إيجار
  utilities, // مرافق (كهرباء، إنترنت)
  equipment, // معدات
  supplies, // مستلزمات
  maintenance, // صيانة
  miscellaneous, // متنوعة
}

enum PaymentMethod { cash, bankTransfer, creditCard, other }

class ExpenseModel extends Equatable {
  final String? id;
  final ExpenseCategory category;
  final String description;
  final double amount;
  final String currency;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final String? referenceNumber;
  final String? attachmentUrl;
  final String createdBy; // Admin user ID
  final DateTime createdAt;
  final bool isVoided;
  final String? voidReason;
  final DateTime? voidedAt;
  final String? voidedBy;

  const ExpenseModel({
    this.id,
    required this.category,
    required this.description,
    required this.amount,
    this.currency = 'EGP',
    required this.date,
    required this.paymentMethod,
    this.referenceNumber,
    this.attachmentUrl,
    required this.createdBy,
    required this.createdAt,
    this.isVoided = false,
    this.voidReason,
    this.voidedAt,
    this.voidedBy,
  });

  String get categoryDisplay {
    switch (category) {
      case ExpenseCategory.advertising:
        return 'إعلانات';
      case ExpenseCategory.packaging:
        return 'تغليف';
      case ExpenseCategory.shipping:
        return 'شحن';
      case ExpenseCategory.salaries:
        return 'رواتب';
      case ExpenseCategory.rent:
        return 'إيجار';
      case ExpenseCategory.utilities:
        return 'مرافق';
      case ExpenseCategory.equipment:
        return 'معدات';
      case ExpenseCategory.supplies:
        return 'مستلزمات';
      case ExpenseCategory.maintenance:
        return 'صيانة';
      case ExpenseCategory.miscellaneous:
        return 'متنوعة';
    }
  }

  String get paymentMethodDisplay {
    switch (paymentMethod) {
      case PaymentMethod.cash:
        return 'نقداً';
      case PaymentMethod.bankTransfer:
        return 'تحويل بنكي';
      case PaymentMethod.creditCard:
        return 'بطاقة ائتمان';
      case PaymentMethod.other:
        return 'أخرى';
    }
  }

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'category': category.name,
      'description': description,
      'amount': amount,
      'currency': currency,
      'date': Timestamp.fromDate(date),
      'paymentMethod': paymentMethod.name,
      'referenceNumber': referenceNumber,
      'attachmentUrl': attachmentUrl,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'isVoided': isVoided,
      'voidReason': voidReason,
      'voidedAt': voidedAt != null ? Timestamp.fromDate(voidedAt!) : null,
      'voidedBy': voidedBy,
    };
  }

  // Create from Firestore
  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ExpenseModel(
      id: doc.id,
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => ExpenseCategory.miscellaneous,
      ),
      description: data['description'] as String,
      amount: (data['amount'] as num).toDouble(),
      currency: data['currency'] as String? ?? 'EGP',
      date: (data['date'] as Timestamp).toDate(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == data['paymentMethod'],
        orElse: () => PaymentMethod.cash,
      ),
      referenceNumber: data['referenceNumber'] as String?,
      attachmentUrl: data['attachmentUrl'] as String?,
      createdBy: data['createdBy'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isVoided: data['isVoided'] as bool? ?? false,
      voidReason: data['voidReason'] as String?,
      voidedAt: data['voidedAt'] != null
          ? (data['voidedAt'] as Timestamp).toDate()
          : null,
      voidedBy: data['voidedBy'] as String?,
    );
  }

  // Copy with
  ExpenseModel copyWith({
    String? id,
    ExpenseCategory? category,
    String? description,
    double? amount,
    String? currency,
    DateTime? date,
    PaymentMethod? paymentMethod,
    String? referenceNumber,
    String? attachmentUrl,
    String? createdBy,
    DateTime? createdAt,
    bool? isVoided,
    String? voidReason,
    DateTime? voidedAt,
    String? voidedBy,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      category: category ?? this.category,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      isVoided: isVoided ?? this.isVoided,
      voidReason: voidReason ?? this.voidReason,
      voidedAt: voidedAt ?? this.voidedAt,
      voidedBy: voidedBy ?? this.voidedBy,
    );
  }

  @override
  List<Object?> get props => [
    id,
    category,
    description,
    amount,
    currency,
    date,
    paymentMethod,
    referenceNumber,
    attachmentUrl,
    createdBy,
    createdAt,
    isVoided,
    voidReason,
    voidedAt,
    voidedBy,
  ];
}
