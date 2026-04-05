import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'add_edit_product_state.dart';


@injectable
class AddEditProductCubit extends Cubit<AddEditProductState> {
  final AddProductUseCase _addProduct;
  final UpdateProductUseCase _updateProduct;
  final GetAllProductsUseCase _getAllProducts;

  AddEditProductCubit({
    required AddProductUseCase addProduct,
    required UpdateProductUseCase updateProduct,
    required GetAllProductsUseCase getAllProducts,
  })  : _addProduct = addProduct,
        _updateProduct = updateProduct,
        _getAllProducts = getAllProducts,
        super(const AddEditProductState());

  Future<void> loadProduct(String? productId) async {
    if (productId == null) {
      emit(state.copyWith(isEditMode: false));
      return;
    }
    emit(state.copyWith(status: AddEditProductStatus.loading));
    final result = await _getAllProducts();
    result.fold(
      (f) => emit(state.copyWith(
        status: AddEditProductStatus.error,
        errorMessage: f.message,
      )),
      (products) {
        try {
          final product = products.firstWhere((p) => p.id == productId);
          emit(state.copyWith(
            status: AddEditProductStatus.initial,
            existingProduct: product,
            isEditMode: true,
          ));
        } catch (_) {
          emit(state.copyWith(
            status: AddEditProductStatus.error,
            errorMessage: 'Product not found',
          ));
        }
      },
    );
  }

  void onBarcodeScanned(String barcode) {
    emit(state.copyWith(scannedBarcode: barcode, isScannerOpen: false));
  }

  void toggleScanner() {
    emit(state.copyWith(isScannerOpen: !state.isScannerOpen));
  }

  void closeScanner() {
    emit(state.copyWith(isScannerOpen: false));
  }

  Future<void> saveProduct({
    required String name,
    required String category,
    required String brand,
    required double sellingPrice,
    required double costPrice,
    required int quantity,
    required int lowStockThreshold,
    String? barcode,
    String? description,
  }) async {
    emit(state.copyWith(
      status: AddEditProductStatus.loading,
      clearError: true,
    ));

    final now = DateTime.now();

    if (state.isEditMode && state.existingProduct != null) {
      // Update existing product
      final updated = state.existingProduct!.copyWith(
        name: name,
        category: category,
        brand: brand,
        sellingPrice: sellingPrice,
        costPrice: costPrice,
        quantity: quantity,
        lowStockThreshold: lowStockThreshold,
        barcode: barcode,
        description: description,
        updatedAt: now,
      );
      final result = await _updateProduct(updated);
      result.fold(
        (f) => emit(state.copyWith(
          status: AddEditProductStatus.error,
          errorMessage: f.message,
        )),
        (_) => emit(state.copyWith(status: AddEditProductStatus.success)),
      );
    } else {
      // Add new product
      final product = Product(
        id: const Uuid().v4(),
        name: name,
        category: category,
        brand: brand,
        sellingPrice: sellingPrice,
        costPrice: costPrice,
        quantity: quantity,
        lowStockThreshold: lowStockThreshold,
        barcode: barcode,
        description: description,
        createdAt: now,
        updatedAt: now,
      );
      final result = await _addProduct(product);
      result.fold(
        (f) => emit(state.copyWith(
          status: AddEditProductStatus.error,
          errorMessage: f.message,
        )),
        (_) => emit(state.copyWith(status: AddEditProductStatus.success)),
      );
    }
  }
}
