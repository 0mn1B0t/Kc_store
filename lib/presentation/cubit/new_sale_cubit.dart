

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';
import 'new_sale_state.dart';

@injectable
class NewSaleCubit extends Cubit<NewSaleState> {
  final GetAllProductsUseCase _getAllProducts;
  final GetProductByBarcodeUseCase _getProductByBarcode;
  final RecordSaleUseCase _recordSale;
  final GenerateReceiptNumberUseCase _generateReceiptNumber;

  NewSaleCubit({
    required GetAllProductsUseCase getAllProducts,
    required GetProductByBarcodeUseCase getProductByBarcode,
    required RecordSaleUseCase recordSale,
    required GenerateReceiptNumberUseCase generateReceiptNumber,
  })  : _getAllProducts = getAllProducts,
        _getProductByBarcode = getProductByBarcode,
        _recordSale = recordSale,
        _generateReceiptNumber = generateReceiptNumber,
        super(const NewSaleState());

  Future<void> loadProducts() async {
    emit(state.copyWith(status: NewSaleStatus.loadingProducts));
    final result = await _getAllProducts();
    result.fold(
      (f) => emit(state.copyWith(
        status: NewSaleStatus.error,
        errorMessage: f.message,
      )),
      (products) => emit(state.copyWith(
        status: NewSaleStatus.ready,
        // Only show products that are in stock
        availableProducts: products.where((p) => !p.isOutOfStock).toList(),
      )),
    );
  }

  // ── Cart actions ────────────────────────────────────────────────────────────

  void addToCart(Product product) {
    final existingIndex =
        state.cartItems.indexWhere((i) => i.product.id == product.id);
    final updatedCart = List<CartItem>.from(state.cartItems);

    if (existingIndex >= 0) {
      final existing = updatedCart[existingIndex];
      if (existing.quantity >= product.quantity) return; // cap at stock
      updatedCart[existingIndex] =
          existing.copyWith(quantity: existing.quantity + 1);
    } else {
      updatedCart.add(CartItem(product: product, quantity: 1));
    }
    emit(state.copyWith(cartItems: updatedCart));
  }

  void removeFromCart(String productId) {
    emit(state.copyWith(
      cartItems: state.cartItems
          .where((i) => i.product.id != productId)
          .toList(),
    ));
  }

  void updateCartQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }
    final updatedCart = state.cartItems.map((item) {
      if (item.product.id == productId) {
        final capped = quantity.clamp(1, item.product.quantity);
        return item.copyWith(quantity: capped);
      }
      return item;
    }).toList();
    emit(state.copyWith(cartItems: updatedCart));
  }

  void clearCart() {
    emit(state.copyWith(cartItems: []));
  }

  // ── Customer details ────────────────────────────────────────────────────────

  void onCustomerNameChanged(String value) {
    emit(state.copyWith(customerName: value));
  }

  void onCustomerPhoneChanged(String value) {
    emit(state.copyWith(customerPhone: value));
  }

  void onDiscountChanged(double value) {
    emit(state.copyWith(discount: value.clamp(0, state.cartSubtotal)));
  }

  void onNotesChanged(String value) {
    emit(state.copyWith(notes: value));
  }

  void onProductSearchChanged(String query) {
    emit(state.copyWith(productSearchQuery: query));
  }

  // ── Barcode scanner ─────────────────────────────────────────────────────────

  void toggleScanner() {
    emit(state.copyWith(isScannerOpen: !state.isScannerOpen));
  }

  void closeScanner() {
    emit(state.copyWith(isScannerOpen: false));
  }

  Future<void> onBarcodeScanned(String barcode) async {
    emit(state.copyWith(isScannerOpen: false));
    final result = await _getProductByBarcode(barcode);
    result.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (product) {
        if (product.isOutOfStock) {
          emit(state.copyWith(
            errorMessage: '${product.name} is out of stock',
          ));
          return;
        }
        addToCart(product);
      },
    );
  }

  // ── Submit sale ─────────────────────────────────────────────────────────────

  Future<void> submitSale() async {
    if (!state.canSubmit) return;

    emit(state.copyWith(
      status: NewSaleStatus.submitting,
      clearError: true,
    ));

    final receiptResult = await _generateReceiptNumber();
    if (receiptResult.isLeft()) {
      emit(state.copyWith(
        status: NewSaleStatus.error,
        errorMessage: receiptResult.fold((f) => f.message, (_) => ''),
      ));
      return;
    }

    final receiptNumber = receiptResult.getOrElse(() => '');
    final subtotal = state.cartSubtotal;
    final total = state.totalAmount;

    final sale = Sale(
      id: const Uuid().v4(),
      receiptNumber: receiptNumber,
      customerName: state.customerName.trim(),
      customerPhone: state.customerPhone.trim(),
      items: state.cartItems.map((i) => i.toSaleItem()).toList(),
      subtotal: subtotal,
      discount: state.discount,
      totalAmount: total,
      notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
      createdAt: DateTime.now(),
    );

    final result = await _recordSale(sale);
    result.fold(
      (f) => emit(state.copyWith(
        status: NewSaleStatus.error,
        errorMessage: f.message,
      )),
      (_) => emit(state.copyWith(
        status: NewSaleStatus.success,
        completedSale: sale,
      )),
    );
  }
}