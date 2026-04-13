import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:injectable/injectable.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'inventory_state.dart';

@injectable
class InventoryCubit extends Cubit<InventoryState> {
  final GetAllProductsUseCase _getAllProducts;
  final DeleteProductUseCase _deleteProduct;

  InventoryCubit({
    required GetAllProductsUseCase getAllProducts,
    required DeleteProductUseCase deleteProduct,
    required SearchProductsUseCase searchProducts,
  })  : _getAllProducts = getAllProducts,
        _deleteProduct = deleteProduct,
        super(const InventoryState());

  Future<void> loadProducts() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _getAllProducts();
    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, errorMessage: failure.message),
      ),
      (products) => emit(
        state.copyWith(
          isLoading: false,
          allProducts: products,
          filteredProducts: _applyFilter(
            products,
            state.activeFilter,
            state.searchQuery,
          ),
        ),
      ),
    );
  }

  void onSearchChanged(String query) {
    final filtered = _applyFilter(state.allProducts, state.activeFilter, query);
    emit(state.copyWith(searchQuery: query, filteredProducts: filtered));
  }

  void onFilterChanged(InventoryFilter filter) {
    final filtered = _applyFilter(state.allProducts, filter, state.searchQuery);
    emit(state.copyWith(activeFilter: filter, filteredProducts: filtered));
  }

  Future<void> deleteProduct(String id) async {
    emit(state.copyWith(isDeleting: true, clearError: true));
    final result = await _deleteProduct(id);
    result.fold(
      (failure) => emit(
        state.copyWith(isDeleting: false, errorMessage: failure.message),
      ),
      (_) {
        final updated = state.allProducts.where((p) => p.id != id).toList();
        emit(
          state.copyWith(
            isDeleting: false,
            allProducts: updated,
            filteredProducts: _applyFilter(
              updated,
              state.activeFilter,
              state.searchQuery,
            ),
            successMessage: 'Product deleted successfully',
          ),
        );
      },
    );
  }

  Future<void> refresh() => loadProducts();

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  List<Product> _applyFilter(
    List<Product> products,
    InventoryFilter filter,
    String query,
  ) {
    var result = products;

    // Apply category/status filter
    switch (filter) {
      case InventoryFilter.all:
        break;
      case InventoryFilter.phones:
        result =
            result.where((p) => p.category.toLowerCase() == 'phone').toList();
        break;
      case InventoryFilter.accessories:
        result = result
            .where((p) => p.category.toLowerCase() == 'accessory')
            .toList();
        break;
      case InventoryFilter.lowStock:
        result = result.where((p) => p.isLowStock && !p.isOutOfStock).toList();
        break;
      case InventoryFilter.outOfStock:
        result = result.where((p) => p.isOutOfStock).toList();
        break;
    }

    // Apply search query
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result
          .where(
            (p) =>
                p.name.toLowerCase().contains(q) ||
                p.brand.toLowerCase().contains(q) ||
                (p.barcode?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }

    return result;
  }
}
