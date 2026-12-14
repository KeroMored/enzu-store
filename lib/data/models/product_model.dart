import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../core/constants/firebase_constants.dart';

class ProductModel extends Equatable {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final double price;
  final double? costPrice; // سعر التكلفة/الشراء
  final double? purchasePrice; // سعر الشراء (alias for costPrice)
  final String category;
  final List<String> images;
  final int stock; // الكمية المتاحة في المخزون
  final int stockQuantity; // alias for stock
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> availableSizes;
  final List<String> availableColors;
  
  // Special Offer fields
  final bool isSpecialOffer;
  final double? originalPrice;
  final String? offerBadge; // 'SALE', 'OFFER', 'خصم', 'عرض خاص' - OPTIONAL
  
  // Badge control
  final bool isBestSeller; // Control Best Seller badge manually
  
  // Bundle/Combo Offer fields ✨ جديد
  final bool isBundle; // هل المنتج عرض مجمع؟
  final List<String>? bundleProductIds; // IDs المنتجات في العرض

  const ProductModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.price,
    this.costPrice,
    double? purchasePrice,
    required this.category,
    required this.images,
    required this.stock,
    int? stockQuantity,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.availableSizes = const [],
    this.availableColors = const [],
    this.isSpecialOffer = false,
    this.originalPrice,
    this.offerBadge,
    this.isBestSeller = false,
    this.isBundle = false, // ✨ جديد
    this.bundleProductIds, // ✨ جديد
  })  : purchasePrice = purchasePrice ?? costPrice,
        stockQuantity = stockQuantity ?? stock;

  // Create from Firestore document
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: data[FirebaseConstants.fieldProductName] ?? '',
      nameAr: data[FirebaseConstants.fieldProductNameAr] ?? '',
      description: data[FirebaseConstants.fieldProductDescription] ?? '',
      descriptionAr: data[FirebaseConstants.fieldProductDescriptionAr] ?? '',
      price: (data[FirebaseConstants.fieldProductPrice] ?? 0).toDouble(),
      costPrice: data[FirebaseConstants.fieldProductCostPrice]?.toDouble(),
      category: data[FirebaseConstants.fieldProductCategory] ?? '',
      images: List<String>.from(
        data[FirebaseConstants.fieldProductImages] ?? [],
      ),
      stock: data[FirebaseConstants.fieldProductStock] ?? 0,
      isActive: data[FirebaseConstants.fieldProductIsActive] ?? true,
      createdAt: (data[FirebaseConstants.fieldProductCreatedAt] as Timestamp)
          .toDate(),
      updatedAt: (data[FirebaseConstants.fieldProductUpdatedAt] as Timestamp)
          .toDate(),
      availableSizes: List<String>.from(data['availableSizes'] ?? []),
      availableColors: List<String>.from(data['availableColors'] ?? []),
      isSpecialOffer: data['isSpecialOffer'] ?? false,
      originalPrice: data['originalPrice']?.toDouble(),
      offerBadge: data['offerBadge'] as String?,
      isBestSeller: data['isBestSeller'] ?? false,
      isBundle: data['isBundle'] ?? false, // ✨ جديد
      bundleProductIds: data['bundleProductIds'] != null 
          ? List<String>.from(data['bundleProductIds']) 
          : null, // ✨ جديد
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      FirebaseConstants.fieldProductName: name,
      FirebaseConstants.fieldProductNameAr: nameAr,
      FirebaseConstants.fieldProductDescription: description,
      FirebaseConstants.fieldProductDescriptionAr: descriptionAr,
      FirebaseConstants.fieldProductPrice: price,
      // Cost price is NOT written here: product documents are world readable
      // (guests need them to browse and to check out) and the cost is the
      // shop's margin. It lives in product_costs/{productId}, admin only.
      FirebaseConstants.fieldProductCategory: category,
      FirebaseConstants.fieldProductImages: images,
      FirebaseConstants.fieldProductStock: stock,
      FirebaseConstants.fieldProductIsActive: isActive,
      FirebaseConstants.fieldProductCreatedAt: Timestamp.fromDate(createdAt),
      FirebaseConstants.fieldProductUpdatedAt: Timestamp.fromDate(updatedAt),
      'availableSizes': availableSizes,
      'availableColors': availableColors,
      'isSpecialOffer': isSpecialOffer,
      'originalPrice': originalPrice,
      'offerBadge': offerBadge,
      'isBestSeller': isBestSeller,
      'isBundle': isBundle, // ✨ جديد
      'bundleProductIds': bundleProductIds, // ✨ جديد
    };
  }

  // Copy with method
  ProductModel copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? description,
    String? descriptionAr,
    double? price,
    double? costPrice,
    String? category,
    List<String>? images,
    int? stock,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? availableSizes,
    List<String>? availableColors,
    bool? isSpecialOffer,
    double? originalPrice,
    String? offerBadge,
    bool? isBestSeller,
    bool? isBundle, // ✨ جديد
    List<String>? bundleProductIds, // ✨ جديد
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      category: category ?? this.category,
      images: images ?? this.images,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      availableSizes: availableSizes ?? this.availableSizes,
      availableColors: availableColors ?? this.availableColors,
      isSpecialOffer: isSpecialOffer ?? this.isSpecialOffer,
      originalPrice: originalPrice ?? this.originalPrice,
      offerBadge: offerBadge ?? this.offerBadge,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      isBundle: isBundle ?? this.isBundle, // ✨ جديد
      bundleProductIds: bundleProductIds ?? this.bundleProductIds, // ✨ جديد
    );
  }

  // Check if product is in stock
  bool get isInStock => stock > 0 && isActive;

  // Get purchase price (for admin calculations)
  double get effectivePurchasePrice => purchasePrice ?? costPrice ?? 0.0;

  // Calculate total inventory value (purchase price × stock)
  double get inventoryValue => effectivePurchasePrice * stock;
  
  // Calculate total sales value (selling price × stock)
  double get potentialRevenue => price * stock;
  
  // Calculate potential profit if all stock sold
  double get potentialProfit => potentialRevenue - inventoryValue;

  // discountPrice - null means no discount
  double? get discountPrice => null;

  // isFeatured - based on category or another logic
  bool get isFeatured => false;

  // sku - product SKU
  String get sku => id;

  // Get primary image
  String? get primaryImage => images.isNotEmpty ? images.first : null;

  // Calculate profit margin
  double? get profitMargin {
    final purchase = effectivePurchasePrice;
    if (purchase <= 0) return null;
    return ((price - purchase) / purchase) * 100;
  }
  
  // Calculate profit per unit
  double get profitPerUnit => price - effectivePurchasePrice;
  
  // Calculate discount percentage
  int? get discountPercentage {
    if (!isSpecialOffer || originalPrice == null || originalPrice! <= 0) return null;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  @override
  List<Object?> get props => [
    id,
    name,
    nameAr,
    description,
    descriptionAr,
    price,
    costPrice,
    category,
    images,
    stock,
    isActive,
    createdAt,
    updatedAt,
    availableSizes,
    availableColors,
    isSpecialOffer,
    originalPrice,
    offerBadge,
    isBestSeller,
    isBundle, // ✨ جديد
    bundleProductIds, // ✨ جديد
  ];
}
