import 'package:equatable/equatable.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';

class CartItem extends Equatable {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  double get subtotal => product.sellingPrice * quantity;

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  SaleItem toSaleItem() => SaleItem(
        productId: product.id,
        productName: product.name,
        productBrand: product.brand,
        quantity: quantity,
        unitPrice: product.sellingPrice,
      );

  @override
  List<Object?> get props => [product, quantity];
}

enum NewSaleStatus {
  initial,
  loadingProducts,
  ready,
  submitting,
  success,
  error
}

class NewSaleState extends Equatable {
  final NewSaleStatus status;
  final List<Product> availableProducts;
  final List<CartItem> cartItems;
  final String customerName;
  final String customerPhone;
  final double discount;
  final String notes;
  final String productSearchQuery;
  final String? errorMessage;
  final Sale? completedSale;
  final bool isScannerOpen;

  const NewSaleState({
    this.status = NewSaleStatus.initial,
    this.availableProducts = const [],
    this.cartItems = const [],
    this.customerName = '',
    this.customerPhone = '',
    this.discount = 0.0,
    this.notes = '',
    this.productSearchQuery = '',
    this.errorMessage,
    this.completedSale,
    this.isScannerOpen = false,
  });

  double get cartSubtotal =>
      cartItems.fold(0, (sum, item) => sum + item.subtotal);
  double get totalAmount => (cartSubtotal - discount).clamp(0, double.infinity);
  int get totalItems => cartItems.fold(0, (sum, item) => sum + item.quantity);
  bool get canSubmit =>
      cartItems.isNotEmpty &&
      customerName.trim().isNotEmpty &&
      customerPhone.trim().isNotEmpty &&
      status != NewSaleStatus.submitting;

  List<Product> get filteredProducts {
    if (productSearchQuery.isEmpty) return availableProducts;
    final q = productSearchQuery.toLowerCase();
    return availableProducts
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.brand.toLowerCase().contains(q) ||
              (p.barcode?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  NewSaleState copyWith({
    NewSaleStatus? status,
    List<Product>? availableProducts,
    List<CartItem>? cartItems,
    String? customerName,
    String? customerPhone,
    double? discount,
    String? notes,
    String? productSearchQuery,
    String? errorMessage,
    Sale? completedSale,
    bool? isScannerOpen,
    bool clearError = false,
  }) {
    return NewSaleState(
      status: status ?? this.status,
      availableProducts: availableProducts ?? this.availableProducts,
      cartItems: cartItems ?? this.cartItems,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      discount: discount ?? this.discount,
      notes: notes ?? this.notes,
      productSearchQuery: productSearchQuery ?? this.productSearchQuery,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      completedSale: completedSale ?? this.completedSale,
      isScannerOpen: isScannerOpen ?? this.isScannerOpen,
    );
  }

  @override
  List<Object?> get props => [
        status,
        availableProducts,
        cartItems,
        customerName,
        customerPhone,
        discount,
        notes,
        productSearchQuery,
        errorMessage,
        completedSale,
        isScannerOpen,
      ];
}
