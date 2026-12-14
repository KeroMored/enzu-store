import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final String id;
  final String name;
  final String nameAr;
  final String? icon;
  final String? imageUrl;
  final int order;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.nameAr,
    this.icon,
    this.imageUrl,
    required this.order,
    this.isActive = true,
  });

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      name: data['name'] ?? '',
      nameAr: data['nameAr'] ?? '',
      icon: data['icon'],
      imageUrl: data['imageUrl'],
      order: data['order'] ?? 0,
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'nameAr': nameAr,
      'icon': icon,
      'imageUrl': imageUrl,
      'order': order,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    nameAr,
    icon,
    imageUrl,
    order,
    isActive,
  ];
}
