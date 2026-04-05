import 'package:phonestore_manager/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.category,
    required super.brand,
    required super.sellingPrice,
    required super.costPrice,
    required super.quantity,
    required super.lowStockThreshold,
    super.barcode,
    super.description,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      brand: map['brand'] as String,
      sellingPrice: (map['selling_price'] as num).toDouble(),
      costPrice: (map['cost_price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      lowStockThreshold: map['low_stock_threshold'] as int,
      barcode: map['barcode'] as String?,
      description: map['description'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'brand': brand,
      'selling_price': sellingPrice,
      'cost_price': costPrice,
      'quantity': quantity,
      'low_stock_threshold': lowStockThreshold,
      'barcode': barcode,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      category: product.category,
      brand: product.brand,
      sellingPrice: product.sellingPrice,
      costPrice: product.costPrice,
      quantity: product.quantity,
      lowStockThreshold: product.lowStockThreshold,
      barcode: product.barcode,
      description: product.description,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );
  }
}
