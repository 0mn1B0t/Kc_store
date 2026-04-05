import 'dart:convert';
import '../../domain/entities/sale.dart';

class SaleItemModel extends SaleItem {
  const SaleItemModel({
    required super.productId,
    required super.productName,
    required super.productBrand,
    required super.quantity,
    required super.unitPrice,
  });

  factory SaleItemModel.fromMap(Map<String, dynamic> map) {
    return SaleItemModel(
      productId: map['product_id'] as String,
      productName: map['product_name'] as String,
      productBrand: map['product_brand'] as String,
      quantity: map['quantity'] as int,
      unitPrice: (map['unit_price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'product_name': productName,
      'product_brand': productBrand,
      'quantity': quantity,
      'unit_price': unitPrice,
    };
  }

  factory SaleItemModel.fromEntity(SaleItem item) {
    return SaleItemModel(
      productId: item.productId,
      productName: item.productName,
      productBrand: item.productBrand,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
    );
  }
}

class SaleModel extends Sale {
  const SaleModel({
    required super.id,
    required super.receiptNumber,
    required super.customerName,
    required super.customerPhone,
    required super.items,
    required super.subtotal,
    required super.discount,
    required super.totalAmount,
    super.notes,
    required super.createdAt,
  });

  factory SaleModel.fromMap(Map<String, dynamic> map) {
    final itemsJson = jsonDecode(map['items'] as String) as List;
    return SaleModel(
      id: map['id'] as String,
      receiptNumber: map['receipt_number'] as String,
      customerName: map['customer_name'] as String,
      customerPhone: map['customer_phone'] as String,
      items: itemsJson
          .map((e) => SaleItemModel.fromMap(e as Map<String, dynamic>))
          .toList(),
      subtotal: (map['subtotal'] as num).toDouble(),
      discount: (map['discount'] as num).toDouble(),
      totalAmount: (map['total_amount'] as num).toDouble(),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'receipt_number': receiptNumber,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'items': jsonEncode(
        items.map((e) => SaleItemModel.fromEntity(e).toMap()).toList(),
      ),
      'subtotal': subtotal,
      'discount': discount,
      'total_amount': totalAmount,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SaleModel.fromEntity(Sale sale) {
    return SaleModel(
      id: sale.id,
      receiptNumber: sale.receiptNumber,
      customerName: sale.customerName,
      customerPhone: sale.customerPhone,
      items: sale.items,
      subtotal: sale.subtotal,
      discount: sale.discount,
      totalAmount: sale.totalAmount,
      notes: sale.notes,
      createdAt: sale.createdAt,
    );
  }
}
