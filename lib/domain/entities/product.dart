import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String category; // e.g. 'Phone', 'Accessory'
  final String brand;
  final double sellingPrice;
  final double costPrice;
  final int quantity;
  final int lowStockThreshold;
  final String? barcode;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.brand,
    required this.sellingPrice,
    required this.costPrice,
    required this.quantity,
    required this.lowStockThreshold,
    this.barcode,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLowStock => quantity <= lowStockThreshold;
  bool get isOutOfStock => quantity == 0;

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? brand,
    double? sellingPrice,
    double? costPrice,
    int? quantity,
    int? lowStockThreshold,
    String? barcode,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      costPrice: costPrice ?? this.costPrice,
      quantity: quantity ?? this.quantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      barcode: barcode ?? this.barcode,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id, name, category, brand, sellingPrice,
        costPrice, quantity, lowStockThreshold,
        barcode, description, createdAt, updatedAt,
      ];
}